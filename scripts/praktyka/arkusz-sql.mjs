// Wspólna część zadań z arkuszy egzaminacyjnych: karta-produktu.mjs, atlas-drzew.mjs,
// salon-rowerowy.mjs. Czyta obrazy, pilnuje zasady „myślnik = 1 test = 1 pkt”
// i zapisuje migrację, którą da się bezpiecznie wkleić do SQL Editora.
import { createHash } from "node:crypto";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, "..", "..");

/** Obraz z katalogu zadania jako plik projektu. Typ bierzemy z treści, nie z nazwy. */
export function obraz(katalog, name) {
  const dane = readFileSync(join(here, katalog, name));
  const typ = dane.subarray(8, 12).toString("latin1") === "WEBP" ? "webp"
    : dane[0] === 0xff && dane[1] === 0xd8 ? "jpeg"
    : dane.subarray(1, 4).toString("latin1") === "PNG" ? "png" : null;
  if (!typ) throw new Error(`${katalog}/${name}: nieobsługiwany format obrazu`);
  return { name, content: `data:image/${typ};base64,` + dane.toString("base64") };
}

/** Wywala generator, zanim powstanie zły plik SQL. */
export function sprawdzZadanie(zrodlo, TASK) {
  const { content_md: SHEET, files: FILES, reference_files: REFERENCE, auto_tests: TESTS } = TASK;
  const blad = (m) => {
    throw new Error(`${zrodlo}: ${m}`);
  };
  const idy = TESTS.map((t) => t.id);
  if (new Set(idy).size !== idy.length) blad("powtórzony identyfikator");
  if (TESTS.length > 80) blad("więcej niż 80 testów");
  for (const t of TESTS) {
    if (t.points !== 1) blad(`${t.id}: każdy myślnik to 1 pkt`);
    if (t.name.length > 200) blad(`${t.id}: nazwa za długa`);
    if (t.type === "source_matches" && t.value.length > 500) blad(`${t.id}: wzorzec dłuższy niż 500 znaków`);
    if (!t.name.startsWith(t.id.toUpperCase() + ". ")) blad(`${t.id}: nazwa nie zaczyna się numerem myślnika`);
    if (t.mode === "regex") new RegExp(t.value);
  }
  const mysliniki = [...SHEET.matchAll(/^- \*\*([WCJ]\d+)\.\*\*/gm)].map((m) => m[1].toLowerCase());
  if (mysliniki.join() !== idy.join()) blad(`myślniki arkusza (${mysliniki.length}) nie odpowiadają testom (${idy.length})`);
  if (SHEET.length > 20000) blad("arkusz dłuższy niż 20000 znaków");
  if (FILES.length > 15) blad("więcej niż 15 plików");
  for (const f of [...FILES, ...REFERENCE]) if (Buffer.byteLength(f.content) > 200000) blad(`${f.name} > 200 KB`);
}

// Długie linie dzielimy na sąsiednie literały ('abc' + nowa linia + 'def' to w SQL
// jeden napis). Przy wklejaniu do SQL Editora linie powyżej ok. 10 tys. znaków
// były łamane w środku zdjęcia i JSON przestawał być poprawny.
const MAX_LINIA = 110;
const sqlStr = (v) => "'" + String(v).split("\n").map((linia) => {
  const znaki = Array.from(linia), kawalki = [];
  for (let i = 0; i < znaki.length; i += MAX_LINIA) kawalki.push(znaki.slice(i, i + MAX_LINIA).join("").replace(/'/g, "''"));
  return kawalki.join("'\n'");
}).join("\n") + "'";
const sqlJson = (v) => sqlStr(JSON.stringify(v, null, 2)) + "::jsonb";

/** Treść migracji: zadanie (idempotentnie) i kontrola, czy zdjęcia dotarły w całości. */
export function zbudujMigracje({ plik, zrodlo, arkusz, TASK }) {
  return `-- =============================================================================
-- ${plik} — zadanie praktyczne „${TASK.title}"
--
-- Uruchom po 058_praktyka_obrazy.sql (pliki graficzne i limit 80 testów).
--
-- PLIK JEST GENEROWANY — nie edytuj go ręcznie.
-- Źródło: scripts/praktyka/${zrodlo}.mjs → node scripts/praktyka/${zrodlo}.mjs
--
-- Część HTML/CSS/JavaScript arkusza ${arkusz} (czerwiec 2026).
-- Każdy myślnik = 1 test automatyczny = 1 pkt, razem ${TASK.auto_tests.length} pkt.
-- =============================================================================

do $$
begin
  if to_regprocedure('public.practical_without_images(jsonb)') is null then
    raise exception 'Brakuje migracji 058_praktyka_obrazy.sql — uruchom ją przed ${plik.slice(0, 3)}.';
  end if;
end $$;

-- Ponowne uruchomienie aktualizuje zadanie zamiast dodawać drugie o tym samym tytule.
insert into practical_tasks (title, summary, content_md, files, is_ready)
select ${sqlStr(TASK.title)}, '', 'w przygotowaniu', '[]'::jsonb, false
where not exists (select 1 from practical_tasks where title = ${sqlStr(TASK.title)});

update practical_tasks set
  summary = ${sqlStr(TASK.summary)},
  content_md = ${sqlStr(TASK.content_md)},
  files = ${sqlJson(TASK.files)},
  reference_files = ${sqlJson(TASK.reference_files)},
  auto_tests = ${sqlJson(TASK.auto_tests)},
  manual_criteria = ${sqlJson(TASK.manual_criteria)},
  default_minutes = ${TASK.default_minutes},
  allow_new_files = ${TASK.allow_new_files},
  student_can_run_tests = ${TASK.student_can_run_tests},
  runtime = 'html',
  is_ready = true,
  updated_at = now()
where title = ${sqlStr(TASK.title)};

-- Kontrola po wklejeniu: czy zdjęcia dotarły w całości. Błąd cofa cały skrypt.
do $$
declare
  v_zle text;
begin
  select string_agg(w.nazwa, ', ') into v_zle
  from (values
${TASK.files.filter((f) => f.content.startsWith("data:image/")).map((f) => `    (${sqlStr(f.name)}, '${createHash("md5").update(f.content).digest("hex")}')`).join(",\n")}
  ) as w(nazwa, suma)
  where not exists (
    select 1 from practical_tasks t, jsonb_array_elements(t.files) f
    where t.title = ${sqlStr(TASK.title)}
      and f->>'name' = w.nazwa and md5(f->>'content') = w.suma
  );
  if v_zle is not null then
    raise exception 'Plik SQL został uszkodzony przy kopiowaniu (%). Skopiuj całość jeszcze raz.', v_zle;
  end if;
end $$;
`;
}

/** Zapisuje migrację, gdy generator uruchomiono bezpośrednio (nie przez import). */
export function zapiszMigracje(meta, opcje) {
  sprawdzZadanie(opcje.zrodlo, opcje.TASK);
  if (!process.argv[1] || fileURLToPath(meta.url) !== process.argv[1]) return;
  const out = join(root, "supabase", opcje.plik);
  mkdirSync(dirname(out), { recursive: true });
  writeFileSync(out, zbudujMigracje(opcje));
  const n = opcje.TASK.auto_tests.length;
  console.log(`supabase/${opcje.plik} — ${n} testów = ${n} pkt`);
}

// --------------------------------------------------------------------------
// Krótkie zapisy testów. Każdy jest za 1 pkt.
// --------------------------------------------------------------------------

/** Znacznik jako selektor w pliku CSS: „a” nie złapie się w środku „main”. */
export const znacznik = (tag) => `(^|[\\s,}>/])${tag}(?![\\w-])`;
/** Klasa jako selektor w pliku CSS: „.logo1”, ale nie „.logo10”. */
export const klasa = (nazwa) => `\\.${nazwa}(?![\\w-])`;
const wRegule = (selektor, deklaracje) =>
  `${selektor}[^{}]*\\{` + [deklaracje].flat().map((d) => `(?=([^}]*[;\\s])?(${d}))`).join("");

/** Zestaw testów dla strony `strona` i arkusza `arkusz` (domyślnie styl.css). */
export function testyStrony(strona, arkusz = "styl.css") {
  const wPliku = (id, name, file, value) => ({ id, name, points: 1, type: "file_content", file, mode: "regex", value, ignoreCase: true });
  return {
    css: (id, name, selector, property, expected) => ({ id, name, points: 1, type: "css_computed", page: strona, selector, property, expected }),
    ileJest: (id, name, selector, min, max = min) => ({ id, name, points: 1, type: "selector_count", page: strona, selector, min, max }),
    tekst: (id, name, selector, value, mode = "equals") => ({ id, name, points: 1, type: "selector_text", page: strona, selector, mode, value, ignoreCase: true }),
    wStronie: (id, name, value) => wPliku(id, name, strona, value),
    // Szerokości i rozmiary w % sprawdzamy w pliku: przeglądarka oblicza je na piksele.
    // Kilka deklaracji = wszystkie w tej samej regule.
    wStylu: (id, name, selektor, deklaracje) => wPliku(id, name, arkusz, wRegule(selektor, deklaracje)),
    // Ta sama cecha w kilku blokach, w dowolnym układzie reguł.
    wStyluKazdy: (id, name, selektory, deklaracja) =>
      wPliku(id, name, arkusz, "^" + selektory.map((s) => `(?=[\\s\\S]*${wRegule(s.replace("(^|", "("), deklaracja)})`).join("")),
    interakcja: (id, name, steps, selector, value) => ({
      id, name, points: 1, type: "interaction", page: strona, steps,
      expect: value === undefined ? { selector, mode: "exists" } : { selector, mode: "regex", value, ignoreCase: true },
    }),
    /** Początek strony, jednakowy we wszystkich arkuszach. */
    naglowekDokumentu: (tytul) => [
      wPliku("w1", "W1. Deklaracja HTML5 <!DOCTYPE html>", strona, "^\\s*(<!--[\\s\\S]*?-->\\s*)*<!DOCTYPE\\s+html\\s*>"),
      { id: "w2", name: "W2. Polski język witryny (lang=\"pl\")", points: 1, type: "selector_attribute", page: strona, selector: "html", attribute: "lang", mode: "regex", value: "^pl(-PL)?$", ignoreCase: true },
      { id: "w3", name: "W3. Kodowanie UTF-8 (meta charset)", points: 1, type: "selector_count", page: strona, selector: 'meta[charset="utf-8" i], meta[http-equiv="content-type" i][content*="utf-8" i]', min: 1, max: 1 },
      { id: "w4", name: `W4. Tytuł strony: ${tytul}`, points: 1, type: "selector_text", page: strona, selector: "title", mode: "equals", value: tytul, ignoreCase: true },
      // Silnik podmienia <link> na <style data-inf03-file> tylko przy poprawnym połączeniu.
      { id: "w5", name: `W5. Arkusz ${arkusz} połączony ze stroną`, points: 1, type: "selector_count", page: strona, selector: `style[data-inf03-file="${arkusz}"]`, min: 1, max: 1 },
    ],
    ukladBlokow: (id, name) => wPliku(id, name, arkusz, "float\\s*:\\s*(left|right)|display\\s*:\\s*(inline-)?(flex|grid)|display\\s*:\\s*inline-block"),
    // Przynajmniej jedna nazwa z sensem i żadnej typu x, ab, funkcja1. Nazwy znaczników
    // (p, h2, li) są w porządku: tak nazywa się tworzone elementy.
    znaczaceNazwy: (id, name) => wPliku(id, name, strona,
      "^(?![\\s\\S]*\\b(function|const|let|var)\\s+((?!([ijep]|h[1-6]|li|ul|id|nr)\\b)[a-z_$][\\w$]?|(funkcja|function|zmienna|variable|test|func|fun|abc|foo|bar)_?\\d*)\\s*[=(;,])[\\s\\S]*\\b(function|const|let|var)\\s+[a-z_$][\\w$]{3,}"),
  };
}

export const klik = (selector) => ({ action: "click", selector });
export const wpisz = (selector, value) => ({ action: "fill", selector, value });
export const dokladnie = (t) => t.replace(/[.*+?^${}()|[\]\\]/g, "\\$&").replace(/ /g, "\\s+");
