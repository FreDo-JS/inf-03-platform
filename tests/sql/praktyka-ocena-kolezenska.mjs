// Migracja 046 — ocenianie koleżeńskie w części praktycznej: przydział pracy po
// oddaniu, anonimowość autora, kompletność oceny, uprawnienia.
import { PGlite } from "@electric-sql/pglite";
import { readFileSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");
const ADMIN = "11111111-1111-1111-1111-111111111111";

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
await db.exec(`insert into auth.users values ('${ADMIN}', 'n@szkola.pl', now()) on conflict do nothing;
  insert into admins(user_id) values ('${ADMIN}') on conflict do nothing;`);

let pass = 0, fail = 0;
const ok = (label, warunek, szczegol = "") => {
  if (warunek) { pass++; console.log("  ok   ", label); }
  else { fail++; console.log("  FAIL ", label, szczegol ? "→ " + szczegol : ""); }
};
const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const blad = async (sql, params = []) => {
  try { await q(sql, params); return ""; } catch (e) { return e.message; }
};
const jakoNauczyciel = () => db.exec(`reset role; select set_config('request.jwt.claim.role','authenticated',false);
  select set_config('request.jwt.claim.sub','${ADMIN}',false); set role authenticated;`);
const jakoUczen = () => db.exec(`reset role; select set_config('request.jwt.claim.role','anon',false);
  select set_config('request.jwt.claim.sub','',false); set role anon;
  select set_config('request.headers','{"x-forwarded-for":"7.7.7.7"}',false);`);
const jakoWlasciciel = () => db.exec("reset role;");

const stan = async (token) => (await q(`select practical_peer_state($1) s`, [token]))[0].s;
const oddaj = async (token) => q(`select practical_submit($1, null, 'completed')`, [token]);
const wyslij = async (token, checks, komentarz = "") =>
  q(`select practical_peer_submit($1, $2::jsonb, $3) r`, [token, JSON.stringify(checks), komentarz]);

// zadanie: 2 kryteria ręczne + 2 testy; wzorzec z tajnym znacznikiem
await jakoWlasciciel();
const [zadanie] = await q(
  `insert into practical_tasks (title, content_md, files, reference_files, auto_tests, manual_criteria, is_ready)
   values ('Wizytówka', '## Arkusz zadania', '[{"name":"index.html","content":"<h1></h1>"}]',
     '[{"name":"index.html","content":"<!-- WZORZEC-TAJNE -->"}]',
     '[{"id":"t1","name":"Jest nagłówek","points":1,"type":"selector_count","page":"index.html","selector":"h1","min":1},
       {"id":"t2","name":"Jest akapit","points":1,"type":"selector_count","page":"index.html","selector":"p","min":1}]',
     '[{"id":"k1","name":"Estetyka","description":"czytelny układ","points":1},
       {"id":"k2","name":"Komentarze w kodzie","points":1}]', true) returning id`);

const nowaSesja = async (peer) => {
  await jakoNauczyciel();
  const [{ s }] = await q(`select practical_create_session($1::uuid, '4e', 60) s`, [zadanie.id]);
  if (peer) await q(`update practical_sessions set peer_review = true where id = $1`, [s.id]);
  await q(`select practical_start_session($1::uuid)`, [s.id]);
  return s;
};
const dolacz = async (pin, imie) => {
  await jakoUczen();
  const [{ r }] = await q(`select practical_join($1, $2) r`, [pin, imie]);
  return r.attempt_token;
};
const pelnaOcena = (lista, met = true) => lista.map((p) => ({ id: p.id, kind: p.kind, met }));

console.log("== SESJA BEZ OCENIANIA KOLEŻEŃSKIEGO ==");
{
  const s = await nowaSesja(false);
  const a = await dolacz(s.pin, "Ala");
  await oddaj(a);
  ok("domyślnie ocenianie jest wyłączone", (await stan(a)).status === "disabled");
}

console.log("\n== PRZYDZIAŁ PRAC ==");
const s = await nowaSesja(true);
const ania = await dolacz(s.pin, "Ania");
const bartek = await dolacz(s.pin, "Bartek");
const celina = await dolacz(s.pin, "Celina");
{
  ok("kto jeszcze pisze, najpierw oddaje swoją pracę", (await stan(ania)).status === "not_submitted");

  await jakoUczen();
  await q(`select practical_save($1, '[{"name":"index.html","content":"<h1>Ania</h1>"}]'::jsonb)`, [ania]);
  await oddaj(ania);
  const st = await stan(ania);
  ok("pierwsza osoba czeka, bo nie ma jeszcze innej oddanej pracy", st.status === "waiting" && st.still_writing === 2,
    JSON.stringify(st));

  await q(`select practical_save($1, '[{"name":"index.html","content":"<h1>Bartek</h1><p>x</p>"}]'::jsonb)`, [bartek]);
  await oddaj(bartek);
  ok("w trakcie trwającej sesji (active) ocena koleżeńska nadal czeka i nie ujawnia cudzych plików (057)",
    (await stan(ania)).status === "waiting" && (await stan(bartek)).status === "waiting");

  await oddaj(celina);
  await jakoNauczyciel();
  await q(`select practical_finish_session($1::uuid)`, [s.id]);
  await jakoUczen();

  const sa = await stan(ania);
  ok("po zakończeniu sesji czekający dostaje cudzą pracę", sa.status === "assigned"
    && sa.files[0].content.includes("Bartek"), JSON.stringify(sa).slice(0, 200));
  ok("kod pracy ma postać P-XXXX", /^P-[0-9A-F]{4}$/.test(sa.code), sa.code);
  const sb = await stan(bartek);
  ok("druga osoba dostaje pracę pierwszej (nikt nie sprawdza siebie)", sb.status === "assigned"
    && sb.files[0].content.includes("Ania"));
  ok("ponowne zapytanie zwraca ten sam przydział", (await stan(ania)).code === sa.code);

  const tekst = JSON.stringify(sa);
  ok("sprawdzający nie widzi imienia autora", !tekst.includes("Bartek\"") && sa.student_name === undefined
    && !/"student_name"/.test(tekst));
  ok("sprawdzający nie widzi wzorca ani parametrów testów", !tekst.includes("TAJNE") && !tekst.includes("selector"));
  ok("arkusz i tryb zadania są w przydziale", sa.content_md === "## Arkusz zadania" && sa.runtime === "html");
  ok("lista: najpierw kryteria, potem testy, bez punktów",
    sa.checklist.map((p) => `${p.kind}:${p.id}`).join() === "criterion:k1,criterion:k2,test:t1,test:t2"
    && sa.checklist[0].points === undefined && sa.checklist[0].description === "czytelny układ",
    JSON.stringify(sa.checklist));

  // Celina po zakończeniu sesji: wolnych prac nie ma → druga opinia
  const sc = await stan(celina);
  ok("ostatnia osoba nie czeka w nieskończoność — dostaje pracę do drugiej opinii", sc.status === "assigned"
    && !sc.files[0].content.includes("Celina"));
}

console.log("\n== WYSŁANIE OCENY ==");
{
  const lista = (await stan(ania)).checklist;
  for (const [opis, checks] of [
    ["niepełna ocena (brak pozycji)", pelnaOcena(lista).slice(1)],
    ["pozycja spoza listy", [...pelnaOcena(lista), { id: "x9", kind: "test", met: true }]],
    ["pozycja zdublowana", [...pelnaOcena(lista), pelnaOcena(lista)[0]]],
    ["zły rodzaj pozycji", pelnaOcena(lista).map((p, i) => (i === 0 ? { ...p, kind: "test" } : p))],
    ["met nie jest wartością logiczną", pelnaOcena(lista).map((p, i) => (i === 0 ? { ...p, met: "tak" } : p))],
  ]) {
    await jakoUczen();
    const e = await blad(`select practical_peer_submit($1, $2::jsonb, '')`, [ania, JSON.stringify(checks)]);
    ok(`${opis}: odrzucone`, e.includes("invalid_checks"), e);
  }
  await jakoUczen();
  const e = await blad(`select practical_peer_submit($1, $2::jsonb, $3)`, [ania, JSON.stringify(pelnaOcena(lista)), "x".repeat(1001)]);
  ok("komentarz ponad 1000 znaków odrzucony", e.includes("comment_too_long"), e);

  const checks = pelnaOcena(lista).map((p) => (p.id === "k2" ? { ...p, met: false } : p));
  const [{ r }] = await wyslij(ania, checks, "  Ładnie, brakuje komentarzy.  ");
  ok("pełna ocena zostaje przyjęta", r.ok === true);
  ok("po wysłaniu stan to done", (await stan(ania)).status === "done");
  const [{ r: r2 }] = await wyslij(ania, pelnaOcena(lista, false), "zmiana");
  ok("drugie wysłanie niczego nie nadpisuje", r2.already === true);

  await jakoNauczyciel();
  const [zapis] = await q(`select r.checks, r.comment, r.submitted_at from practical_peer_reviews r
    join practical_attempts a on a.id = r.reviewer_attempt_id where a.student_name = 'Ania' and a.session_id = $1`, [s.id]);
  ok("nauczyciel widzi ocenę z odpowiedziami i komentarzem (przyciętym)",
    zapis.checks.length === 4 && zapis.checks.find((c) => c.id === "k2").met === false
    && zapis.comment === "Ładnie, brakuje komentarzy." && zapis.submitted_at !== null, JSON.stringify(zapis));

  const [{ procent }] = await q(`select final_percent procent from practical_attempts where student_name = 'Bartek' and session_id = $1`, [s.id]);
  ok("ocena koleżeńska nie zmienia wyniku pracy", procent === null, String(procent));

  await jakoUczen();
  const e2 = await blad(`select practical_peer_submit($1, '[]'::jsonb, '')`, ["zly-token"]);
  ok("zły token: odmowa", e2.includes("attempt_invalid"), e2);
}

console.log("\n== CZEKANIE I ZAKOŃCZENIE SESJI ==");
{
  const s2 = await nowaSesja(true);
  const x = await dolacz(s2.pin, "Xawery");
  const y = await dolacz(s2.pin, "Yvonne");
  await jakoUczen();
  await oddaj(x);
  ok("czeka, dopóki ktoś inny pisze", (await stan(x)).status === "waiting");
  await jakoNauczyciel();
  await q(`select practical_finish_session($1::uuid)`, [s2.id]);
  await jakoUczen();
  const sx = await stan(x);
  ok("po zakończeniu sesji (wymuszone oddanie) dostaje pracę", sx.status === "assigned", JSON.stringify(sx));
  void y;

  const s3 = await nowaSesja(true);
  const solo = await dolacz(s3.pin, "Samotny");
  await jakoUczen();
  await oddaj(solo);
  await jakoNauczyciel();
  await q(`select practical_finish_session($1::uuid)`, [s3.id]);
  await jakoUczen();
  ok("jedyny uczeń w sesji po jej zakończeniu: nothing", (await stan(solo)).status === "nothing");
}

console.log("\n== UPRAWNIENIA ==");
{
  await jakoUczen();
  let czyta = true;
  try { czyta = (await q(`select 1 from practical_peer_reviews`)).length >= 0; } catch { czyta = false; }
  ok("uczeń nie czyta tabeli ocen bezpośrednio", czyta === false);
  const e = await blad(`select practical_peer_checklist(t) from practical_tasks t`);
  ok("uczeń nie wywoła funkcji pomocniczej bezpośrednio", e !== "", e);

  await jakoWlasciciel();
  await db.exec(`insert into auth.users values ('22222222-2222-2222-2222-222222222222', 'obcy@x.pl', now()) on conflict do nothing;`);
  await db.exec(`reset role; select set_config('request.jwt.claim.role','authenticated',false);
    select set_config('request.jwt.claim.sub','22222222-2222-2222-2222-222222222222',false); set role authenticated;`);
  const widzi = (await q(`select count(*)::int n from practical_peer_reviews`))[0].n;
  ok("zalogowany nie-nauczyciel nie widzi ocen", widzi === 0, String(widzi));
  await jakoWlasciciel();
  const wszystkie = (await q(`select count(*)::int n from practical_peer_reviews`))[0].n;
  ok("w bazie są przydziały z testu", wszystkie >= 4, String(wszystkie));
}

console.log("\n== POWTARZALNOŚĆ ==");
{
  await jakoWlasciciel();
  const przed = (await q(`select count(*)::int n from practical_peer_reviews`))[0].n;
  await db.exec(read("046_praktyka_ocena_kolezenska.sql"));
  const po = (await q(`select count(*)::int n from practical_peer_reviews`))[0].n;
  ok("ponowne uruchomienie migracji nie rusza danych", przed === po);
  const [{ peer }] = await q(`select peer_review peer from practical_sessions where id = $1`, [s.id]);
  ok("…ani włącznika przy sesji", peer === true);
}

console.log(`\n${pass} ok, ${fail} fail`);
process.exit(fail ? 1 : 0);
