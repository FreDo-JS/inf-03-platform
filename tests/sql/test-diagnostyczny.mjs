// Migracje 048–049 — test diagnostyczny w zakładce Teoria: treść, ocena po stronie serwera,
// rozbicie na działy, limity i uprawnienia (uczeń tylko przez funkcje, wyniki widzi nauczyciel).
import { PGlite } from "@electric-sql/pglite";
import { execFileSync } from "node:child_process";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { PYTANIA, zbudujTest, PLIK_SQL } from "../../scripts/testy/diagnostyczny-inf03.mjs";

const repo = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const root = join(repo, "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");
const ADMIN = "11111111-1111-1111-1111-111111111111";

let pass = 0, fail = 0;
const ok = (label, warunek, szczegol = "") => {
  if (warunek) { pass++; console.log("  ok   ", label); }
  else { fail++; console.log("  FAIL ", label, szczegol ? "→ " + szczegol : ""); }
};

console.log("== PLIK Z TREŚCIĄ JEST ŚWIEŻY ==");
{
  const norm = (s) => s.replace(/\r\n/g, "\n");
  const oryginal = read(PLIK_SQL);
  const docs = join(repo, "docs", "test-diagnostyczny-inf03.md");
  const docsOryginal = readFileSync(docs, "utf8");
  execFileSync(process.execPath, [join(repo, "scripts", "testy", "diagnostyczny-inf03.mjs")], { stdio: "pipe" });
  const po = read(PLIK_SQL);
  const docsPo = readFileSync(docs, "utf8");
  // oddajemy oryginalne bajty, żeby test nie zostawiał zmian w git status (CRLF na Windowsie)
  writeFileSync(root + PLIK_SQL, oryginal);
  writeFileSync(docs, docsOryginal);
  ok(`${PLIK_SQL} odpowiada scripts/testy/diagnostyczny-inf03.mjs`, norm(oryginal) === norm(po));
  ok("docs/test-diagnostyczny-inf03.md odpowiada skryptowi", norm(docsOryginal) === norm(docsPo));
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
await db.exec(`insert into auth.users values ('${ADMIN}', 'n@szkola.pl', now()) on conflict do nothing;
  insert into admins(user_id) values ('${ADMIN}') on conflict do nothing;`);

const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const jakoUczen = () => db.exec(`reset role; select set_config('request.jwt.claim.role','anon',false);
  select set_config('request.jwt.claim.sub','',false); set role anon;`);
const jakoNauczyciel = () => db.exec(`reset role; select set_config('request.jwt.claim.role','authenticated',false);
  select set_config('request.jwt.claim.sub','${ADMIN}',false); set role authenticated;`);
const jakoObcy = () => db.exec(`reset role; select set_config('request.jwt.claim.role','authenticated',false);
  select set_config('request.jwt.claim.sub','22222222-2222-2222-2222-222222222222',false); set role authenticated;`);
const jakoWlasciciel = () => db.exec("reset role;");
const blad = async (sql, params = []) => {
  try { await db.query(sql, params); return "przeszło"; } catch (e) { return e.message; }
};
// Każde wywołanie z innego „adresu”, żeby limit z jednego IP nie mieszał w testach oceny.
let nrAdresu = 0;
const nowyAdres = () => db.exec(`select set_config('request.headers', '{"x-real-ip":"10.0.0.${++nrAdresu}"}', false)`);

const { questions, keys, meta, sections } = zbudujTest(PYTANIA);
// jsonb układa klucze obiektów po swojemu — porównujemy po posortowaniu kluczy
const kanon = (v) => JSON.stringify(v, (_, x) => (x && typeof x === "object" && !Array.isArray(x) ? Object.fromEntries(Object.entries(x).sort()) : x));

/** Komplet poprawnych odpowiedzi w kształcie, jaki wysyła przeglądarka. */
const poprawne = questions.map((p, i) => {
  const k = keys[i];
  if (p.type === "gaps") return k.map((w) => w[0]);
  if (p.type === "multi" || p.type === "matching") return k;
  return k[0];
});

const oddaj = async (imie, klasa, odpowiedzi, czas = 600) => {
  await nowyAdres();
  return (await q(`select diagnostic_submit('inf03', $1, $2, $3::jsonb, $4) r`,
    [imie, klasa, JSON.stringify(odpowiedzi), czas]))[0].r;
};

console.log("\n== TREŚĆ TESTU ==");
{
  await jakoWlasciciel();
  const [t] = await q(`select title, qualification, jsonb_array_length(questions) n, sections, questions, keys, meta
    from diagnostic_tests where id = 'inf03'`);
  ok("test INF.03 jest w bazie z 60 pytaniami", t?.n === 60 && t.qualification === "inf03", JSON.stringify(t?.n));
  ok("treść w bazie = treść ze skryptu (pytania, klucz, metadane, działy)",
    kanon(t.questions) === kanon(questions) && kanon(t.keys) === kanon(keys) &&
    kanon(t.meta) === kanon(meta) && kanon(t.sections) === kanon(sections));
  const typy = new Set(questions.map((p) => p.type));
  ok("są wszystkie typy: ABCD, checkboxy, luki, przeciąganie par, krótka odpowiedź",
    ["closed", "multi", "gaps", "matching", "input"].every((x) => typy.has(x)), [...typy].join());
  const pozycje = questions.map((p, i) => (p.type === "closed" ? p.options.indexOf(keys[i][0]) : -1)).filter((x) => x >= 0);
  const najwiecej = Math.max(...[0, 1, 2, 3].map((x) => pozycje.filter((p) => p === x).length));
  ok("poprawne odpowiedzi ABCD rozłożone równo (żadna pozycja > 40%)", najwiecej / pozycje.length <= 0.4,
    `${najwiecej}/${pozycje.length}`);
  const podtematy = (await q(`select id from subtopics`)).map((r) => r.id);
  const bezPodtematu = meta.filter((m) => !podtematy.includes(m.podtemat)).map((m) => m.podtemat);
  ok("każde pytanie wskazuje istniejący podtemat mapy", bezPodtematu.length === 0, bezPodtematu.join(", "));
  const notatki = (await q(`select subtopic_id from subtopic_notes`)).map((r) => r.subtopic_id);
  const bezTeorii = meta.filter((m) => !notatki.includes(m.podtemat)).map((m) => m.podtemat);
  ok("…i ten podtemat ma teorię (przycisk „powtórz” ma dokąd prowadzić)", bezTeorii.length === 0, bezTeorii.join(", "));

  // CHECK pilnuje kształtu treści
  const zly = await blad(`update diagnostic_tests set keys = keys - 0 where id = 'inf03'`);
  ok("klucz krótszy od listy pytań odrzucony przez CHECK", zly.includes("diagnostic_tests_valid"), zly);
  const zlyDzial = await blad(`update diagnostic_tests set meta = jsonb_set(meta, '{0,dzial}', '"nieznany"') where id = 'inf03'`);
  ok("pytanie z działem spoza listy działów odrzucone", zlyDzial.includes("diagnostic_tests_valid"), zlyDzial);
  const wszystkie = await blad(`update diagnostic_tests set keys = jsonb_set(keys, '{${questions.findIndex((p) => p.type === "multi")}}',
    questions -> ${questions.findIndex((p) => p.type === "multi")} -> 'options') where id = 'inf03'`);
  ok("checkboxy z kluczem „wszystkie poprawne” odrzucone", wszystkie.includes("diagnostic_tests_valid"), wszystkie);
  const zamk = questions.findIndex((p) => p.type === "closed");
  const kodZly = await blad(`update diagnostic_tests set questions = jsonb_set(questions, '{${zamk},code}', '123') where id = 'inf03'`);
  ok("kod pod pytaniem musi być tekstem", kodZly.includes("diagnostic_tests_valid"), kodZly);
  const ponownie = await blad(read(PLIK_SQL));
  ok("ponowne wgranie 049 przechodzi (on conflict → aktualizacja)", ponownie === "przeszło", ponownie);
}

console.log("\n== UCZEŃ: POBRANIE PYTAŃ ==");
{
  await jakoUczen();
  const [{ r }] = await q(`select diagnostic_get('inf03') r`);
  ok("uczeń dostaje 60 pytań i działy", r.questions.length === 60 && r.sections.length === sections.length);
  const tekst = JSON.stringify(r);
  ok("bez klucza i bez wyjaśnień", !("keys" in r) && !tekst.includes(meta[0].wyjasnienie) && r.meta.every((m) => Object.keys(m).join() === "dzial,podtemat"));
  ok("przy każdym pytaniu dział i podtemat", r.meta.length === 60 && r.meta[0].dzial === meta[0].dzial);
  const [{ r: brak }] = await q(`select diagnostic_get('nie-ma') r`);
  ok("nieznany test → null", brak === null);
  ok("uczeń nie czyta tabeli z kluczem", (await blad(`select keys from diagnostic_tests`)) !== "przeszło" ||
    (await q(`select 1 from diagnostic_tests`)).length === 0);
}

console.log("\n== UCZEŃ: ODDANIE I OCENA ==");
{
  await jakoUczen();
  const r = await oddaj("Ola Nowak", "2a", poprawne, 1234);
  ok("komplet poprawnych = 60/60", r.score === 60 && r.total === 60, `${r.score}/${r.total}`);
  ok("rozbicie na działy sumuje się do wyniku, kolejność jak w działach",
    r.breakdown.reduce((s, d) => s + d.score, 0) === 60 && r.breakdown.map((d) => d.id).join() === sections.map((s) => s.id).join());
  ok("rozbicie: SQL ma 10 pytań, wszystkie dobrze", JSON.stringify(r.breakdown.find((d) => d.id === "sql")) ===
    JSON.stringify({ id: "sql", score: 10, title: "Bazy danych i SQL", total: 10 }), JSON.stringify(r.breakdown.find((d) => d.id === "sql")));
  ok("po oddaniu uczeń dostaje klucz i wyjaśnienia", r.keys.length === 60 && r.explanations[0] === meta[0].wyjasnienie);

  const puste = await oddaj("Jan", "2a", []);
  ok("brak odpowiedzi = 0 pkt, wszystkie działy 0", puste.score === 0 && puste.breakdown.every((d) => d.score === 0));

  // pojedyncze typy: odpowiedź błędna obok poprawnej
  const zmien = (i, v) => poprawne.map((x, j) => (j === i ? v : x));
  const iMulti = questions.findIndex((p) => p.type === "multi");
  const nadmiar = [...keys[iMulti], questions[iMulti].options.find((o) => !keys[iMulti].includes(o))];
  ok("checkboxy: komplet + jedna nadmiarowa → pytanie źle (pułapka z EXCEPT/UNION)",
    (await oddaj("T1", "2a", zmien(iMulti, nadmiar))).results[iMulti] === false);
  ok("checkboxy: niepełny komplet → źle", (await oddaj("T2", "2a", zmien(iMulti, keys[iMulti].slice(1)))).results[iMulti] === false);
  ok("checkboxy: kolejność zaznaczeń bez znaczenia",
    (await oddaj("T3", "2a", zmien(iMulti, [...keys[iMulti]].reverse()))).results[iMulti] === true);

  const iLuki = questions.findIndex((p) => p.type === "gaps" && keys[questions.indexOf(p)].length >= 2);
  const lukiZle = keys[iLuki].map((w) => w[0]);
  lukiZle[1] = "zle";
  ok("luki: jedna zła luka → całe pytanie źle", (await oddaj("T4", "2a", zmien(iLuki, lukiZle))).results[iLuki] === false);
  const iCout = questions.findIndex((p) => p.type === "gaps" && p.code.includes("suma [[2]]"));
  const wariant = keys[iCout].map((w) => w[w.length - 1].toUpperCase());
  ok("luki: drugi wariant i inna wielkość liter (std::cout → STD::COUT) zaliczone",
    (await oddaj("T5", "2a", zmien(iCout, wariant))).results[iCout] === true, JSON.stringify(wariant));

  const iPary = questions.findIndex((p) => p.type === "matching");
  const zamienione = [...keys[iPary]];
  [zamienione[0], zamienione[1]] = [zamienione[1], zamienione[0]];
  ok("pary: dwie zamienione → źle", (await oddaj("T6", "2a", zmien(iPary, zamienione))).results[iPary] === false);

  const iInput = questions.findIndex((p) => p.type === "input" && keys[questions.indexOf(p)].includes("1,4,2,5"));
  ok("krótka odpowiedź: akceptowany wariant zapisu", (await oddaj("T7", "2a", zmien(iInput, "  1,4,2,5 "))).results[iInput] === true);
  const iZamk = questions.findIndex((p) => p.type === "closed");
  const zla = questions[iZamk].options.find((o) => o !== keys[iZamk][0]);
  ok("ABCD: błędna opcja → źle", (await oddaj("T8", "2a", zmien(iZamk, zla))).results[iZamk] === false);
  ok("ABCD: tablica zamiast napisu → źle, bez wyjątku", (await oddaj("T9", "2a", zmien(iZamk, [keys[iZamk][0]]))).results[iZamk] === false);

  ok("klasa INF.04 odrzucona", (await blad(`select diagnostic_submit('inf03', 'Ala', '3a', '[]'::jsonb, 0)`)).includes("invalid_class"));
  ok("nieznana klasa odrzucona", (await blad(`select diagnostic_submit('inf03', 'Ala', '9z', '[]'::jsonb, 0)`)).includes("invalid_class"));
  ok("puste imię odrzucone", (await blad(`select diagnostic_submit('inf03', '   ', '2a', '[]'::jsonb, 0)`)).includes("invalid_name"));
  ok("za dużo odpowiedzi odrzucone", (await blad(`select diagnostic_submit('inf03', 'Ala', '2a', $1::jsonb, 0)`,
    [JSON.stringify(Array(61).fill("x"))])).includes("invalid_answers"));
  ok("nieznany test odrzucony", (await blad(`select diagnostic_submit('xx', 'Ala', '2a', '[]'::jsonb, 0)`)).includes("test_not_found"));
}

console.log("\n== LIMITY ==");
{
  await jakoUczen();
  await nowyAdres();
  await q(`select diagnostic_submit('inf03', 'Kuba', '4e', '[]'::jsonb, 10)`);
  ok("ta sama osoba z tej samej klasy drugi raz w ciągu minuty → rate_limited",
    (await blad(`select diagnostic_submit('inf03', 'kuba', '4e', '[]'::jsonb, 10)`)).includes("rate_limited"));
  ok("…ale kolega z tego samego komputera przechodzi",
    (await blad(`select diagnostic_submit('inf03', 'Zosia', '4e', '[]'::jsonb, 10)`)) === "przeszło");
  // 120 podejść z jednego adresu w 10 minut
  await jakoWlasciciel();
  const hash = (await q(`select encode(sha256(convert_to('10.9.9.9', 'UTF8')), 'hex') h`))[0].h;
  await db.query(`insert into diagnostic_attempts (test_id, student_name, class_name, score, total, breakdown, results, duration_sec, ip_hash)
    select 'inf03', 'Uczeń ' || g, '2a', 0, 60, '[]', '[]', 0, $1 from generate_series(1, 120) g`, [hash]);
  await jakoUczen();
  await db.exec(`select set_config('request.headers', '{"x-real-ip":"10.9.9.9"}', false)`);
  ok("121. podejście z jednego adresu w 10 minut → rate_limited",
    (await blad(`select diagnostic_submit('inf03', 'Nowy', '2a', '[]'::jsonb, 0)`)).includes("rate_limited"));
  const [{ r: czas }] = await (async () => { await nowyAdres(); return q(`select diagnostic_submit('inf03', 'Czas', '2a', '[]'::jsonb, 999999) r`); })();
  await jakoWlasciciel();
  const [zapis] = await q(`select duration_sec, ip_hash from diagnostic_attempts where id = $1`, [czas.id]);
  ok("czas z przeglądarki przycięty do doby", zapis.duration_sec === 86400, String(zapis.duration_sec));
  ok("adres zapisany wyłącznie jako skrót", /^[0-9a-f]{64}$/.test(zapis.ip_hash) && !zapis.ip_hash.includes("10.0"));
}

console.log("\n== UPRAWNIENIA ==");
{
  for (const [kto, jako] of [["uczeń", jakoUczen], ["konto bez uprawnień", jakoObcy]]) {
    await jako();
    ok(`${kto}: nie czyta podejść`, (await q(`select 1 from diagnostic_attempts`)).length === 0);
    ok(`${kto}: nie czyta testu z kluczem`, (await q(`select 1 from diagnostic_tests`)).length === 0);
    ok(`${kto}: nie dopisze podejścia wprost`, (await blad(`insert into diagnostic_attempts (test_id, student_name, class_name, score,
      total, breakdown, results, duration_sec, ip_hash) values ('inf03', 'X', '2a', 60, 60, '[]', '[]', 0, repeat('a', 64))`)) !== "przeszło");
    ok(`${kto}: nie skasuje podejść`, (await q(`delete from diagnostic_attempts returning 1`)).length === 0);
    ok(`${kto}: nie zmieni treści testu`, (await blad(`update diagnostic_tests set title = 'x' returning 1`)) !== "przeszło" ||
      (await q(`update diagnostic_tests set title = 'x' returning 1`)).length === 0);
    ok(`${kto}: nie wywoła oceny ani walidacji wprost`,
      (await blad(`select diagnostic_grade('input', '["a"]', '"a"')`)) !== "przeszło" &&
      (await blad(`select diagnostic_test_valid('[]', '[]', '[]', '[]')`)) !== "przeszło");
  }
  await jakoNauczyciel();
  const wszystkie = await q(`select student_name, breakdown, answers from diagnostic_attempts`);
  ok("nauczyciel widzi wszystkie podejścia z rozbiciem na działy", wszystkie.length > 100 && wszystkie.some((a) => a.student_name === "Ola Nowak"));
  ok("nauczyciel czyta treść testu z kluczem (podgląd odpowiedzi)", (await q(`select keys from diagnostic_tests`)).length === 1);
  const ola = wszystkie.find((a) => a.student_name === "Ola Nowak");
  ok("odpowiedzi ucznia zapisane w kolejności pytań", ola.answers.length === 60 && JSON.stringify(ola.answers[0]) === JSON.stringify(poprawne[0]));
  const usun = await q(`delete from diagnostic_attempts where student_name = 'Jan' returning 1`);
  ok("nauczyciel kasuje podejście", usun.length === 1);
  ok("nauczyciel nie dopisze podejścia z pominięciem oceny", (await blad(`insert into diagnostic_attempts (test_id, student_name,
    class_name, score, total, breakdown, results, duration_sec, ip_hash) values ('inf03', 'X', '2a', 60, 60, '[]', '[]', 0, repeat('a', 64))`)) !== "przeszło");
  await jakoWlasciciel();
}

console.log(`\n${pass} ok, ${fail} fail`);
process.exit(fail ? 1 : 0);
