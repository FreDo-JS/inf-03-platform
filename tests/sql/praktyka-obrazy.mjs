// Migracja 058_praktyka_obrazy.sql — obrazy w zadaniach praktycznych:
// - nazwy i treść plików graficznych (tylko rastrowe data URI, bez SVG i HTML),
// - limit 80 testów w zadaniu,
// - uczeń nie podmieni obrazu z zadania (zapis, oddanie), ale może go nie odsyłać,
// - poczekalnia nie dostaje obrazów, a stan podejścia nie powtarza ich w plikach ucznia,
// - funkcja pomocnicza jest zabrana uczniowi, a migrację można wgrać ponownie.
import { PGlite } from "@electric-sql/pglite";
import { readFileSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");
const PLIK = "058_praktyka_obrazy.sql";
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
await db.exec(`
  insert into auth.users values ('${ADMIN}', 'admin@szkola.pl', now()) on conflict do nothing;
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
const jakoAnon = (ip) => db.exec(`reset role; select set_config('request.jwt.claim.role','anon',false);
  select set_config('request.jwt.claim.sub','',false); set role anon;
  select set_config('request.headers','{"x-forwarded-for":"${ip}"}',false);`);
const jakoWlasciciel = () => db.exec("reset role;");

const FOTO = { name: "foto.webp", content: "data:image/webp;base64,UklGRgAA" };
const WIDOK = { name: "widok-strony.png", content: "data:image/png;base64,iVBORw0K" };
const HTML = { name: "index.html", content: "<h1>Start</h1>" };

console.log("== 1. WALIDACJA PLIKÓW ==");
{
  const wazne = async (pliki) => (await q(`select public.practical_files_valid($1::jsonb) v`, [JSON.stringify(pliki)]))[0].v;
  ok("obrazy png, jpg, jpeg, gif, webp przechodzą", await wazne([
    WIDOK, FOTO,
    { name: "a.jpg", content: "data:image/jpeg;base64,AAAA" },
    { name: "b.jpeg", content: "data:image/jpeg;base64,AAA=" },
    { name: "c.gif", content: "data:image/gif;base64,AA==" },
  ]));
  for (const [opis, plik] of [
    ["SVG (może mieć skrypt)", { name: "x.svg", content: "data:image/svg+xml;base64,AAAA" }],
    ["SVG pod nazwą .png", { name: "x.png", content: "data:image/svg+xml;base64,AAAA" }],
    ["HTML pod nazwą .png", { name: "x.png", content: "data:text/html;base64,AAAA" }],
    ["zwykły tekst pod nazwą .png", { name: "x.png", content: "<script>alert(1)</script>" }],
    ["adres z internetu", { name: "x.png", content: "https://example.com/x.png" }],
    ["dopisek za obrazem", { name: "x.png", content: 'data:image/png;base64,AAAA" onerror="alert(1)' }],
    ["pusty obraz", { name: "x.png", content: "" }],
    ["obraz ponad 200 KB", { name: "x.png", content: "data:image/png;base64," + "A".repeat(200000) }],
  ]) ok(`odrzucone: ${opis}`, (await wazne([plik])) === false);
}

console.log("\n== 2. LIMIT TESTÓW ==");
{
  const testy = (n) => JSON.stringify(Array.from({ length: n }, (_, i) => ({ id: `t${i}`, name: `Test ${i}`, points: 1, type: "no_js_errors", page: "index.html" })));
  const wazne = async (n) => (await q(`select public.practical_tests_valid($1::jsonb) v`, [testy(n)]))[0].v;
  ok("80 testów przechodzi", await wazne(80));
  ok("81 testów jest odrzucone", (await wazne(81)) === false);
}

console.log("\n== 3. SESJA Z OBRAZAMI ==");
{
  const pliki = [HTML, FOTO, WIDOK];
  const [zad] = await q(`
    insert into practical_tasks (title, content_md, files, allow_new_files, is_ready)
    values ('Test 058', 'Treść', $1::jsonb, false, true) returning id`, [JSON.stringify(pliki)]);
  await jakoAdmin();
  const [{ s }] = await q(`select practical_create_session($1::uuid, '4a', 45) s`, [zad.id]);

  await jakoAnon("10.5.0.1");
  const [{ r: wej }] = await q(`select practical_join($1, 'Ola') r`, [s.pin]);
  const tok = wej.attempt_token;
  const nazwy = (l) => l.map((f) => f.name).join();
  const stan = async () => (await q(`select practical_state($1) r`, [tok]))[0].r;

  const lobby = await stan();
  ok("poczekalnia nie wysyła obrazów", nazwy(lobby.task.files) === "index.html" && nazwy(lobby.files) === "index.html",
    `${nazwy(lobby.task.files)} | ${nazwy(lobby.files)}`);

  await jakoAdmin();
  await q(`select practical_start_session($1::uuid)`, [s.id]);
  await jakoAnon("10.5.0.1");
  const praca = await stan();
  ok("po starcie obrazy przychodzą z zadaniem", nazwy(praca.task.files) === "index.html,foto.webp,widok-strony.png", nazwy(praca.task.files));
  ok("pliki ucznia nie powtarzają obrazów zadania", nazwy(praca.files) === "index.html", nazwy(praca.files));

  const moje = { ...HTML, content: '<img src="foto.webp">' };
  const podmiana = [moje, { ...FOTO, content: "data:image/webp;base64,BBBB" }];
  const e1 = await blad(`select practical_save($1, $2::jsonb)`, [tok, JSON.stringify(podmiana)]);
  ok("zapis z podmienionym obrazem odrzucony", e1.includes("locked_file_modified"), e1);
  const e2 = await blad(`select practical_submit($1, $2::jsonb, 'completed')`, [tok, JSON.stringify(podmiana)]);
  ok("oddanie z podmienionym obrazem odrzucone", e2.includes("locked_file_modified"), e2);
  const e3 = await blad(`select practical_save($1, $2::jsonb)`, [tok, JSON.stringify([moje, { name: "obcy.png", content: WIDOK.content }])]);
  ok("nowy obraz spoza zadania odrzucony", e3 !== "", e3);

  const e4 = await blad(`select practical_submit($1, $2::jsonb, 'completed')`, [tok, JSON.stringify([moje])]);
  ok("oddanie bez odsyłania obrazów przechodzi", e4 === "", e4);

  await jakoWlasciciel();
  const [pr] = await q(`select files from practical_attempts where session_id = $1 and student_name = 'Ola'`, [s.id]);
  ok("oddana praca ma kod ucznia", pr.files.find((f) => f.name === "index.html")?.content === moje.content);
  const [{ r: pelne }] = await q(
    `select public.practical_restore_locked_files(t, $2::jsonb) r from practical_tasks t where id = $1`,
    [zad.id, JSON.stringify([moje, { ...FOTO, content: "data:image/webp;base64,BBBB" }])]);
  ok("odtworzenie przywraca wzorzec obrazu i dokłada brakujący",
    nazwy(pelne) === "index.html,foto.webp,widok-strony.png" && pelne[1].content === FOTO.content && pelne[0].content === moje.content,
    nazwy(pelne));
}

console.log("\n== 4. UPRAWNIENIA I IDEMPOTENCJA ==");
{
  await jakoAnon("10.5.0.2");
  const e = await blad(`select public.practical_without_images('[]'::jsonb)`);
  ok("uczeń nie wywoła funkcji pomocniczej", /permission denied/.test(e), e);
  await jakoWlasciciel();
  ok("migrację można wgrać ponownie", (await db.exec(read(PLIK)).then(() => true, (x) => (console.log(x.message), false))));
}

console.log(`\n${pass} ok, ${fail} fail`);
process.exit(fail ? 1 : 0);
