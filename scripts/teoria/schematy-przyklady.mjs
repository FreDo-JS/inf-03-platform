// Generator migracji 052: dwa rysunki schematów blokowych w notatce „alg-schematy”.
//
//   node scripts/teoria/schematy-przyklady.mjs
//     → supabase/052_schematy_blokowe_przyklady.sql
//
// Notatki nie mogą mieć obrazków ani HTML-a (TheoryMarkdown), więc schematy są
// narysowane znakami w bloku ```text (rozgałęzienie: większa z dwóch liczb,
// pętla: suma od 1 do n).
//
// Treść pochodzi z tego samego pliku co 035 (scripts/teoria/algorytmy/alg-schematy.md),
// więc świeża baza i baza po aktualizacji mają ten sam tekst. 035 wstawia notatki
// z `on conflict do nothing`, dlatego do już wgranej bazy treść trafia tutaj —
// podmieniamy ją TYLKO wtedy, gdy w bazie jest dokładnie stara wersja z 035
// (porównanie skrótu md5). Notatka poprawiona przez nauczyciela zostaje nietknięta.
// tests/sql/schematy-przyklady.mjs sprawdza, czy plik SQL jest świeży.
import { readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const repo = join(here, "..", "..");
const ID = "alg-schematy";
// md5 notatki sprzed zmiany (wersja z migracji 035 do commitu 86705c4), końce linii LF
const STARY_MD5 = "852c16ef99bb5a4313e31cf01459f227";

const tresc = readFileSync(join(here, "algorytmy", `${ID}.md`), "utf8").replace(/\r\n/g, "\n").trim();
for (const znak of ["przykład 1 — rozgałęzienie", "przykład 2 — pętla", "```text"]) {
  if (!tresc.includes(znak)) throw new Error(`${ID}.md: brak „${znak}” — to nie jest wersja ze schematami`);
}
if (tresc.length > 20000) throw new Error(`${ID}.md: maks. 20000 znaków (ma ${tresc.length})`);

/** Cudzysłów dolarowy z etykietą, której nie ma w treści. */
function dq(tekst) {
  let n = 0;
  let tag;
  do tag = `$t${n++}$`;
  while (tekst.includes(tag));
  return `${tag}${tekst}${tag}`;
}

const sql = `-- =============================================================================
-- 052_schematy_blokowe_przyklady.sql — dwa rysunki schematów blokowych w teorii
-- podtematu „${ID}” (dział algorytmy): rozgałęzienie i pętla.
--
-- Uruchom po 035_teoria_multimedia_algorytmy_cpp_php.sql.
--
-- PLIK GENEROWANY: node scripts/teoria/schematy-przyklady.mjs
-- Treść notatki: scripts/teoria/algorytmy/${ID}.md (to samo źródło co w 035).
--
-- Notatka jest podmieniana tylko wtedy, gdy w bazie jest dokładnie jej stara
-- wersja z 035; tekst poprawiony przez nauczyciela zostaje nietknięty.
-- Można uruchamiać wielokrotnie.
-- =============================================================================

update subtopic_notes
set content_md = ${dq(tresc)}
where subtopic_id = '${ID}'
  and md5(replace(content_md, E'\\r\\n', E'\\n')) = '${STARY_MD5}';
`;

writeFileSync(join(repo, "supabase", "052_schematy_blokowe_przyklady.sql"), sql, "utf8");
console.log(`052_schematy_blokowe_przyklady.sql: notatka ${tresc.length} znaków`);
