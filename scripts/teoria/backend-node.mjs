// Generator migracji 045: temat 6 działu inf04-web przechodzi z ASP.NET Core na Node.js + Express.
//
//   node scripts/teoria/backend-node.mjs
//     → supabase/045_backend_node_express.sql
//
// Identyfikator podtematu zostaje `inf04-backend-aspnet` — postęp klas, linki i notatka są do niego
// przypięte, a zmiana klucza rozjechałaby je bezpowrotnie. Zmieniamy tylko to, co widać:
// tytuł podtematu, opis działu, link do dokumentacji i treść notatki.
//
// Treść notatki pochodzi z tego samego pliku, z którego generuje się 041
// (scripts/teoria/inf04-web/inf04-backend-aspnet.md), więc świeża baza i baza po
// aktualizacji mają ten sam tekst. Starą notatkę podmieniamy tylko wtedy, gdy to wciąż
// opracowanie o ASP.NET z 041 — poprawki nauczyciela zostają (jak w generatorze teorii).
// tests/sql/backend-node.mjs sprawdza, czy plik SQL jest świeży.
import { readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const repo = join(here, "..", "..");
const ID = "inf04-backend-aspnet";
const tresc = readFileSync(join(here, "inf04-web", `${ID}.md`), "utf8").replace(/\r\n/g, "\n").trim();
if (!tresc.startsWith("**W skrócie:** **Node.js**")) throw new Error(`${ID}.md nie jest notatką o Node.js`);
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
-- 045_backend_node_express.sql — INF.04, dział „Zaawansowane aplikacje webowe (React)”,
-- temat 6: backend w Node.js + Express zamiast ASP.NET Core Web API.
--
-- Uruchom po 041_teoria_inf04_desktop_inf04_mobile_inf04_web.sql.
--
-- PLIK GENEROWANY: node scripts/teoria/backend-node.mjs
-- Treść notatki: scripts/teoria/inf04-web/${ID}.md (to samo źródło co w 041).
--
-- Identyfikator podtematu zostaje bez zmian (postęp klas jest do niego przypięty).
-- Notatka jest podmieniana tylko wtedy, gdy to wciąż opracowanie o ASP.NET z 041;
-- tekst poprawiony przez nauczyciela zostaje nietknięty. Można uruchamiać wielokrotnie.
-- =============================================================================

update categories
set description = replace(description, 'backend ASP.NET Core', 'backend w Node.js i Express')
where id = 'inf04-web' and description like '%backend ASP.NET Core%';

update subtopics
set title = 'Backend w Node.js i Express — serwer WWW, REST API i komunikacja z frontendem'
where id = '${ID}'
  and title = 'Backend w ASP.NET Core Web API i komunikacja z frontendem';

update subtopic_links
set label = 'Express — pierwsze kroki (Hello world, routing)',
    url = 'https://expressjs.com/en/starter/hello-world.html'
where subtopic_id = '${ID}'
  and url = 'https://learn.microsoft.com/en-us/aspnet/core/web-api/';

insert into subtopic_links (subtopic_id, label, url, sort_order)
select s.id, l.label, l.url, l.sort_order
from (values
  ('Express — middleware',                  'https://expressjs.com/en/guide/using-middleware.html', 1),
  ('Node.js — dokumentacja (Learn)',        'https://nodejs.org/en/learn', 2)
) as l(label, url, sort_order)
join subtopics s on s.id = '${ID}'
where not exists (select 1 from subtopic_links x where x.subtopic_id = s.id and x.url = l.url);

update subtopic_notes
set content_md = ${dq(tresc)}
where subtopic_id = '${ID}'
  and content_md like '**W skrócie:** **ASP.NET Core Web API**%';
`;

writeFileSync(join(repo, "supabase", "045_backend_node_express.sql"), sql, "utf8");
console.log(`045_backend_node_express.sql: notatka ${tresc.length} znaków`);
