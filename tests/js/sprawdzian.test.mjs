// Sprawdzian bez utraty pracy: ponawianie, autozapis, szkic testu, jedna karta, powrót do pracy.
// Same funkcje bez Reacta; zachowanie bazy sprawdza tests/sql/sprawdzian-bez-utraty.mjs.
import test from "node:test";
import assert from "node:assert/strict";
import { build as esbuild } from "esbuild";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const repo = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
async function loadTs(relPath) {
  const res = await esbuild({
    entryPoints: [join(repo, relPath)],
    bundle: true,
    write: false,
    format: "esm",
    platform: "node",
    alias: { "@": repo },
  });
  return import("data:text/javascript;base64," + Buffer.from(res.outputFiles[0].text).toString("base64"));
}
const [exam, draft, lock, saver, work, validation, parse] = await Promise.all(
  ["exam", "testDraft", "tabLock", "practical/saver", "practical/localWork", "validation", "practical/parse"].map((f) =>
    loadTs(`lib/${f}.ts`),
  ),
);

// --- ponawianie ---------------------------------------------------------------

test("ponawiamy tylko to, co za chwilę może się udać", () => {
  for (const err of [
    { message: "TypeError: Failed to fetch" }, // brak sieci
    { message: "<html>503 Service Temporarily Unavailable</html>" }, // limit nginx
    { code: "", message: "" },
    { code: "57014", message: "canceling statement due to statement timeout" },
    { code: "53300", message: "too many connections" },
    { code: "40001", message: "could not serialize access" },
    { code: "PGRST000", message: "Could not connect with the database" },
    { code: "PGRST003", message: "Timed out acquiring connection" },
  ])
    assert.equal(exam.isRetryable(err), true, JSON.stringify(err));
  for (const err of [
    null,
    undefined,
    { code: "22023", message: "attempt_invalid" },
    { code: "23505", message: "duplicate_attempt" },
    { code: "42501", message: "not_authorized" },
    { code: "P0002", message: "attempt_not_found" },
    { code: "PGRST202", message: "Could not find the function" },
  ])
    assert.equal(exam.isRetryable(err), false, JSON.stringify(err));
});

test("odstępy rosną, mają sufit i rozrzut", () => {
  assert.deepEqual([0, 1, 2, 3, 4, 5, 99].map((n) => exam.retryDelayMs(n, 0.5)), [1000, 2000, 4000, 8000, 15000, 15000, 15000]);
  assert.equal(exam.retryDelayMs(-3, 0.5), 1000);
  const probki = Array.from({ length: 200 }, () => exam.retryDelayMs(3));
  assert.ok(probki.every((ms) => ms >= 4000 && ms <= 12000));
  assert.ok(new Set(probki).size > 100, "cała klasa nie może ponawiać w tej samej chwili");
  assert.equal(exam.jitterMs(20000, 0), 17000);
  assert.equal(exam.jitterMs(20000, 1), 23000);
});

test("rozpoznanie starszej bazy", () => {
  assert.ok(exam.isMissingFunction({ code: "PGRST202" }));
  assert.ok(!exam.isMissingFunction({ code: "22023" }) && !exam.isMissingFunction(null));
  assert.ok(exam.isMissingColumn({ code: "42703" }) && exam.isMissingColumn({ code: "PGRST204" }));
  assert.ok(!exam.isMissingColumn({ code: "42501" }));
  assert.ok(exam.isError({ message: "ERROR: already_submitted" }, "attempt_invalid", "already_submitted"));
  assert.ok(!exam.isError({ message: "Failed to fetch" }, "attempt_invalid"));
});

// --- autozapis pracy praktycznej ------------------------------------------------

/** Serwer sterowany z testu: każde wysłanie czeka, aż test poda wynik. */
function atrapa(t) {
  t.mock.timers.enable({ apis: ["setTimeout", "Date"], now: 1_000_000 });
  const wyslania = [];
  const statusy = [];
  const s = saver.createSaver({
    send: () => new Promise((resolve, reject) => wyslania.push({ resolve, reject })),
    onStatus: (x) => statusy.push(x),
  });
  const mija = async (ms) => {
    t.mock.timers.tick(ms);
    for (let i = 0; i < 5; i++) await Promise.resolve();
  };
  const odpowiedz = async (i, wynik) => {
    wyslania[i].resolve(wynik);
    for (let k = 0; k < 5; k++) await Promise.resolve();
  };
  return { s, wyslania, statusy, mija, odpowiedz };
}

test("zapis: znak wpisany w trakcie wysyłania nie udaje zapisanego", async (t) => {
  const { s, wyslania, statusy, mija, odpowiedz } = atrapa(t);
  s.change();
  await mija(3000);
  assert.equal(wyslania.length, 1);
  s.change(); // uczeń pisze dalej, zanim serwer odpowie
  await odpowiedz(0, "saved");
  assert.equal(s.dirty(), true);
  assert.notEqual(statusy.at(-1), "saved");
  await mija(3000);
  assert.equal(wyslania.length, 2);
  await odpowiedz(1, "saved");
  assert.equal(s.dirty(), false);
  assert.equal(statusy.at(-1), "saved");
});

test("zapis: „za często” to nie „zapisano”", async (t) => {
  const { s, wyslania, statusy, mija, odpowiedz } = atrapa(t);
  s.change();
  await mija(3000);
  await odpowiedz(0, "throttled");
  assert.equal(s.dirty(), true);
  assert.ok(!statusy.includes("saved"));
  await mija(1200);
  assert.equal(wyslania.length, 2);
  await odpowiedz(1, "saved");
  assert.equal(s.dirty(), false);
});

test("zapis: ciągłe pisanie nie odkłada zapisu w nieskończoność", async (t) => {
  const { s, wyslania, mija } = atrapa(t);
  for (let ms = 0; ms < 15000; ms += 500) {
    s.change();
    await mija(500);
  }
  assert.equal(wyslania.length, 1);
});

test("zapis: awaria serwera daje coraz rzadsze próby, a pisanie ich nie odsuwa", async (t) => {
  const { s, wyslania, statusy, mija, odpowiedz } = atrapa(t);
  s.change();
  await mija(3000);
  for (let i = 0; i < 6; i++) {
    if (i % 2) wyslania[i].reject(new Error("sieć"));
    else wyslania[i].resolve("retry");
    await mija(0);
    assert.equal(statusy.at(-1), "error");
    assert.equal(wyslania.length, i + 1, "żadnych natychmiastowych powtórek");
    s.change();
    await mija(22_500); // najdłuższy możliwy odstęp
    assert.equal(wyslania.length, i + 2);
  }
  await odpowiedz(6, "saved");
  assert.equal(s.dirty(), false);
});

test("zapis: złe pliki czekają na poprawkę, koniec pracy zatrzymuje wszystko", async (t) => {
  const { s, wyslania, mija, odpowiedz } = atrapa(t);
  s.change();
  await mija(3000);
  await odpowiedz(0, "invalid");
  await mija(60_000);
  assert.equal(wyslania.length, 1);
  s.change();
  await mija(3000);
  assert.equal(wyslania.length, 2);
  await odpowiedz(1, "stop");
  s.stop();
  s.change();
  s.flush();
  await mija(60_000);
  assert.equal(wyslania.length, 2);
  assert.equal(s.dirty(), true);
  s.resume(); // oddanie się nie udało, uczeń pisze dalej
  await mija(0);
  assert.equal(wyslania.length, 3);
});

test("zapis: odpowiedź sprzed wczytania pracy od nowa nic nie zmienia", async (t) => {
  const { s, wyslania, mija, odpowiedz } = atrapa(t);
  s.change();
  await mija(3000);
  s.reset();
  s.change();
  await odpowiedz(0, "saved");
  assert.equal(s.dirty(), true);
  await mija(3000);
  assert.equal(wyslania.length, 2);
});

// --- powrót do pracy praktycznej --------------------------------------------------

test("powrót do pracy: kopia dostępu wygasa i nie przyjmuje śmieci", () => {
  const now = 50_000_000;
  const raw = JSON.stringify({ v: 1, token: "abc", name: "Ola", started: true, seenAt: now - 1000 });
  assert.deepEqual(work.parseBackup(raw, now), { token: "abc", name: "Ola", started: true, seenAt: now - 1000 });
  assert.equal(work.parseBackup(raw, now + 13 * 3600_000), null);
  for (const zly of [null, "", "{", "[]", "null", "1", '{"v":2}', JSON.stringify({ v: 1, token: "", name: "a", seenAt: now })])
    assert.equal(work.parseBackup(zly, now), null, String(zly));
});

test("powrót do pracy: niezapisana treść tylko do tej samej pracy i tylko nowsza od serwera", () => {
  const files = [{ name: "index.html", content: "<p>nowe</p>" }];
  const at = Date.parse("2026-12-22T10:00:00Z");
  const raw = JSON.stringify({ v: 1, attemptId: "a1", at, files });
  assert.deepEqual(work.parseUnsaved(raw, "a1", "2026-12-22T09:59:50Z"), files);
  assert.deepEqual(work.parseUnsaved(raw, "a1", null), files);
  assert.equal(work.parseUnsaved(raw, "a2", null), null);
  assert.equal(work.parseUnsaved(raw, "a1", "2026-12-22T10:01:00Z"), null);
  assert.equal(work.parseUnsaved(JSON.stringify({ v: 1, attemptId: "a1", at, files: [] }), "a1", null), null);
});

// --- szkic testu ------------------------------------------------------------------

const PYTANIA = [
  { type: "single", text: "1", options: ["a", "b"] },
  { type: "matching", text: "2", left: ["x", "y"], right: ["1", "2"] },
  { type: "single", text: "3", options: ["a", "b"] },
];
const SZKIC = {
  v: 1,
  sessionId: "s",
  name: "Ola",
  step: 1,
  order: [2, 0, 1],
  rightColumns: { 1: ["2", "1"] },
  answers: ["a", null, "b"],
  endsAt: 1_000_000,
  seenAt: 900_000,
};

test("szkic testu: wraca w to samo miejsce", () => {
  const d = draft.parseTestDraft(JSON.stringify(SZKIC), 950_000);
  assert.ok(d);
  const u = draft.restoreLayout(d, PYTANIA);
  assert.deepEqual([u.step, u.order, u.rightColumns[1], u.answers], [1, [2, 0, 1], ["2", "1"], d.answers]);
});

test("szkic testu: po czasie znika, uszkodzony nie psuje strony", () => {
  assert.equal(draft.parseTestDraft(JSON.stringify(SZKIC), 1_000_000 + 5 * 60_000 + 1), null);
  for (const zly of [null, "", "{", "[]", "7", JSON.stringify({ ...SZKIC, v: 9 }), JSON.stringify({ ...SZKIC, endsAt: "x" }), JSON.stringify({ ...SZKIC, answers: null })])
    assert.equal(draft.parseTestDraft(zly, 950_000), null, String(zly));
  const uklad = (zmiana) => draft.restoreLayout(draft.parseTestDraft(JSON.stringify({ ...SZKIC, ...zmiana }), 950_000), PYTANIA);
  assert.equal(uklad({ order: [0, 0, 1] }), null, "powtórzone pytanie");
  assert.equal(uklad({ order: [0, 1, 3] }), null, "pytanie spoza testu");
  assert.equal(uklad({ order: [0, 1] }), null, "za mało pytań");
  assert.equal(uklad({ step: 3 }), null);
  assert.deepEqual(uklad({ rightColumns: { 1: ["1", "haker"] } }).rightColumns[1], ["1", "2"]);
});

test("odpowiedzi z serwera sprawdzamy, zanim trafią na ekran", () => {
  assert.equal(validation.parseQuizAnswers("nie lista", 3), null);
  const o = validation.parseQuizAnswers(["a", ["x", null], null], 3);
  assert.equal(o.length, 3);
  assert.equal(o[0], "a");
  assert.equal(validation.parseTestProgress(null), null);
  assert.deepEqual(validation.parseOpenSessions({}), []);
  assert.deepEqual(validation.parseOpenSessions([null, 1, { id: "nie-uuid" }]), []);
  const id = "11111111-1111-4111-8111-111111111111";
  const [s] = validation.parseOpenSessions([
    { id, student_name: "Ola", test_title: "T", started_at: "a", ends_at: "b", saved_at: null, answered: 3, total: 40, tab_switches: 2, resumes: 1, locked: true },
  ]);
  assert.deepEqual([s.id, s.studentName, s.answered, s.total, s.locked, s.savedAt], [id, "Ola", 3, 40, true, null]);
  assert.equal(parse.parseLateFiles({ ok: true }), true);
  assert.equal(parse.parseLateFiles({ ok: false }), false);
  assert.equal(parse.parseLateFiles(null), false);
});

// --- jedna karta ------------------------------------------------------------------

test("dwie karty: pracuje ta, która zaczęła wcześniej, a po awarii przejmuje druga", () => {
  const now = 100_000;
  const wpis = (tabId, since, at = now - 500) => ({ tabId, since, at });
  assert.equal(lock.lockDecision(null, "b", null, now), "work");
  assert.equal(lock.lockDecision(wpis("b", 5), "b", 5, now), "work");
  assert.equal(lock.lockDecision(wpis("a", 5), "b", null, now), "yield");
  assert.equal(lock.lockDecision(wpis("a", 5), "b", 9, now), "yield");
  assert.equal(lock.lockDecision(wpis("a", 9), "b", 5, now), "work");
  assert.equal(lock.lockDecision(wpis("a", 5, now - lock.LOCK_STALE_MS), "b", null, now), "work");
  // równy start: dokładnie jedna z kart ustępuje
  assert.notEqual(lock.lockDecision(wpis("a", 7), "b", 7, now), lock.lockDecision(wpis("b", 7), "a", 7, now));
  for (const zly of [null, "", "{", "null", '{"tabId":1,"at":2}']) assert.equal(lock.parseLock(zly), null);
});
