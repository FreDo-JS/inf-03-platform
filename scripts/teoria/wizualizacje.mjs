// Generator migracji 062 i 063: dopisują znaczniki animacji i rysunków do notatek, które są już w bazie.
//
//   node scripts/teoria/wizualizacje.mjs   → supabase/062_wizualizacje_teorii.sql, supabase/063_wizualizacje_teorii_2.sql
//
// Źródłem są same notatki .md: szukamy w nich linii `![opis](#wizualizacja-…)`, po której
// jest pusta linia i nagłówek. Świeża baza dostaje znaczniki z plików *_teoria_*.sql, a te migracje
// są dla baz, w których te notatki już są (tamte pliki ich nie nadpisują).
// Nowy rysunek trafia do ostatniej paczki. Gdy była już wgrana na produkcję, dodaj następną paczkę.
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const PACZKI = [
  {
    plik: "062_wizualizacje_teorii.sql",
    podtytul: "animacje i rysunki w notatkach z teorią",
    poPlikach: "034–036, 039, 044, 050",
    // zamknięta lista: ten plik jest już wdrożony i ma się nie zmieniać
    id: [
      "sortowanie", "sortowanie-z-quicksort", "wyszukiwanie-binarne", "wyszukiwanie-binarne-10", "css-flexbox", "css-position",
      "animacje-css", "sql-join", "wskazniki", "barwy-rgb-cmyk", "kolo-barw", "kontrast-tekstu", "raster-wektor",
      "topologie-sieci", "erd-symbole", "model-pudelkowy", "pozycja-przy-komputerze",
    ],
  },
  {
    plik: "063_wizualizacje_teorii_2.sql",
    podtytul: "druga partia animacji i rysunków w teorii",
    poPlikach: "034–036, 039–043, 050",
    id: null, // wszystkie pozostałe
  },
];

const wstawki = [];
for (const dzial of readdirSync(here, { withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => d.name).sort()) {
  for (const plik of readdirSync(join(here, dzial)).filter((f) => f.endsWith(".md")).sort()) {
    const linie = readFileSync(join(here, dzial, plik), "utf8").replace(/\r\n/g, "\n").trim().split("\n");
    linie.forEach((znacznik, i) => {
      const m = znacznik.match(/^!\[[^\]]+\]\(#wizualizacja-([a-z0-9-]+)\)$/);
      if (!m) return;
      const naglowek = linie[i + 2] ?? "";
      if (linie[i - 1] !== "" || linie[i + 1] !== "" || !/^#{2,3} /.test(naglowek)) {
        throw new Error(`${dzial}/${plik}: znacznik ${m[1]} musi stać sam, z pustą linią przed i po, tuż przed nagłówkiem`);
      }
      if (linie.filter((l) => l === naglowek).length !== 1) throw new Error(`${dzial}/${plik}: nagłówek „${naglowek}” się powtarza`);
      wstawki.push({ lekcja: plik.replace(/\.md$/, ""), id: m[1], znacznik, naglowek });
    });
  }
}
if (wstawki.length === 0) throw new Error("Nie ma żadnych znaczników w notatkach");

const q = (s) => `'${s.replace(/'/g, "''")}'`;
const sql = ({ plik, podtytul, poPlikach }, wstawki) => `-- =============================================================================
-- ${plik} — ${podtytul}
--
-- Uruchom po 033 i plikach z teorią (${poPlikach}).
--
-- PLIK GENEROWANY: node scripts/teoria/wizualizacje.mjs (źródło: notatki .md).
-- Dopisuje do notatek tylko jedną linię ze znacznikiem, tuż przed podanym
-- nagłówkiem. Reszta tekstu, także zmiany nauczyciela, zostaje bez zmian.
-- Gdy nagłówka już nie ma, notatka jest pomijana. Można uruchomić wiele razy.
-- Starsza wersja aplikacji pomija znaczniki, więc kolejność z wdrożeniem
-- aplikacji jest dowolna.
-- =============================================================================

do $$
declare
  w record;
  ile int := 0;
  zmienione int;
begin
  if to_regclass('public.subtopic_notes') is null then
    raise exception 'Brakuje migracji 033_subtopic_notes.sql — uruchom ją przed ${plik.slice(0, 3)}.';
  end if;

  for w in
    select * from (values
${wstawki
  .map(
    (x) => `      (${q(x.lekcja)}, ${q(x.id)},
       ${q(x.znacznik)},
       ${q(x.naglowek)})`,
  )
  .join(",\n")}
    ) as v(lekcja, wizualizacja, znacznik, naglowek)
  loop
    update subtopic_notes n
       set content_md = nowa.tresc
      from (
        select s.subtopic_id,
               replace(t.tekst,
                 E'\\n' || w.naglowek || E'\\n',
                 E'\\n' || w.znacznik || E'\\n\\n' || w.naglowek || E'\\n') as tresc,
               t.tekst
          from subtopic_notes s
         cross join lateral (select replace(s.content_md, E'\\r\\n', E'\\n') as tekst) t
         where s.subtopic_id = w.lekcja
      ) nowa
     where n.subtopic_id = nowa.subtopic_id
       and nowa.tresc <> nowa.tekst
       and strpos(n.content_md, '(#wizualizacja-' || w.wizualizacja || ')') = 0
       and char_length(nowa.tresc) <= 20000;
    get diagnostics zmienione = row_count;
    ile := ile + zmienione;
  end loop;

  raise notice 'Dopisane animacje i rysunki: %', ile;
end $$;
`;
const znane = new Set(PACZKI.flatMap((p) => p.id ?? []));
for (const p of PACZKI) {
  const moje = wstawki.filter((w) => (p.id ? p.id.includes(w.id) : !znane.has(w.id)));
  if (p.id && moje.length !== p.id.length) throw new Error(`${p.plik}: w notatkach brakuje znaczników z listy`);
  writeFileSync(join(here, "..", "..", "supabase", p.plik), sql(p, moje));
  console.log(`supabase/${p.plik}: ${moje.length} wstawek`);
}
