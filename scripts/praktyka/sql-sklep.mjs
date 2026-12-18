// Zadanie praktyczne „Kwerendy SQL: Sklep komputerowy (INF.03)" — źródło migracji 054.
//
// Generowane z .mjs analogicznie do react-lista.mjs i sklep-meblowy.mjs:
// ten sam plik czyta weryfikacja (uruchamia wszystkie testy SQL na bazie i wzorcu).
//
//   node scripts/praktyka/sql-sklep.mjs    → supabase/054_praktyka_sql_zadanie.sql
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, "..", "..");

// Realistyczny zrzut w stylu phpMyAdmin / MariaDB spotykany na arkuszach INF.03
const BAZA_SQL = `-- Zrzut bazy danych: sklep_komputerowy (MariaDB / INF.03)
SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

CREATE TABLE \`kategorie\` (
  \`id\` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  \`nazwa\` varchar(60) NOT NULL,
  PRIMARY KEY (\`id\`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;

INSERT INTO \`kategorie\` (\`id\`, \`nazwa\`) VALUES
(1, 'Procesory'),
(2, 'Karty graficzne'),
(3, 'Dyski SSD'),
(4, 'Monitory');

CREATE TABLE \`produkty\` (
  \`id\` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  \`kategoria_id\` int(11) UNSIGNED NOT NULL,
  \`nazwa\` varchar(120) NOT NULL,
  \`producent\` varchar(60) NOT NULL,
  \`cena\` decimal(10,2) NOT NULL,
  \`stan\` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (\`id\`),
  KEY \`idx_kategoria\` (\`kategoria_id\`),
  FOREIGN KEY (\`kategoria_id\`) REFERENCES \`kategorie\`(\`id\`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;

INSERT INTO \`produkty\` (\`id\`, \`kategoria_id\`, \`nazwa\`, \`producent\`, \`cena\`, \`stan\`) VALUES
(1, 1, 'Ryzen 5 7600', 'AMD', 899.00, 12),
(2, 1, 'Core i5-14400F', 'Intel', 849.00, 8),
(3, 2, 'GeForce RTX 4060', 'NVIDIA', 1399.00, 5),
(4, 2, 'Radeon RX 7600', 'AMD', 1199.00, 0),
(5, 3, 'SSD NVMe 1TB', 'Kingston', 269.00, 25),
(6, 3, 'SSD NVMe 2TB', 'Samsung', 549.00, 14),
(7, 4, 'Monitor 27 IPS', 'Dell', 999.00, 6),
(8, 4, 'Monitor 24 VA', 'AOC', 529.00, 11);

CREATE TABLE \`zamowienia\` (
  \`id\` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  \`produkt_id\` int(11) UNSIGNED NOT NULL,
  \`klient\` varchar(80) NOT NULL,
  \`ilosc\` int(11) NOT NULL,
  \`data_zamowienia\` date NOT NULL,
  PRIMARY KEY (\`id\`),
  FOREIGN KEY (\`produkt_id\`) REFERENCES \`produkty\`(\`id\`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;

INSERT INTO \`zamowienia\` (\`id\`, \`produkt_id\`, \`klient\`, \`ilosc\`, \`data_zamowienia\`) VALUES
(1, 1, 'Anna Nowak', 1, '2026-03-10'),
(2, 5, 'Piotr Kowalski', 2, '2026-03-12'),
(3, 3, 'Anna Nowak', 1, '2026-04-02'),
(4, 8, 'Marek Zielinski', 2, '2026-04-15'),
(5, 6, 'Katarzyna Lis', 1, '2026-05-01');

COMMIT;
`;

const START_KWERENDY = `-- Wpisz poniżej 4 kwerendy oddzielone średnikami, dokładnie w kolejności z arkusza.
-- Bazę możesz podejrzeć w zakładce „Schemat bazy” w panelu wyników po prawej.

-- Zapytanie 1:


-- Zapytanie 2:


-- Zapytanie 3:


-- Zapytanie 4:
`;

const REF_KWERENDY = `-- Zapytanie 1: dostępne produkty poniżej 1000 zł, posortowane rosnąco po cenie
SELECT nazwa, producent, cena
FROM produkty
WHERE stan > 0 AND cena < 1000
ORDER BY cena ASC;

-- Zapytanie 2: liczba produktów i średnia cena (zaokrąglona do 2 miejsc) w każdej kategorii
SELECT k.nazwa, COUNT(p.id) AS liczba_produktow, ROUND(AVG(p.cena), 2) AS srednia_cena
FROM kategorie k
JOIN produkty p ON p.kategoria_id = k.id
GROUP BY k.nazwa
ORDER BY k.nazwa ASC;

-- Zapytanie 3: dodanie nowego produktu
INSERT INTO produkty (kategoria_id, nazwa, producent, cena, stan)
VALUES (3, 'SSD SATA 512GB', 'Crucial', 159.00, 20);

-- Zapytanie 4: obniżka ceny monitorów o 10% (kategoria_id = 4)
UPDATE produkty
SET cena = ROUND(cena * 0.9, 2)
WHERE kategoria_id = 4;
`;

const CONTENT_MD = `## Kwerendy SQL: Sklep komputerowy (INF.03)

Czas: **45 minut**. Pracujesz w pliku \`kwerendy.sql\`. Plik \`baza.sql\` zawiera
strukturę oraz dane startowe sklepu komputerowego (tabele \`kategorie\`, \`produkty\`,
\`zamowienia\`) i jest tylko do podglądu.

### Polecenia (zapisz kolejno 4 zapytania w pliku \`kwerendy.sql\`)

1. **Zapytanie 1 (SELECT z filtrem i sortowaniem):**
   Wybierz kolumny \`nazwa\`, \`producent\` oraz \`cena\` z tabeli \`produkty\` dla wszystkich
   towarów, które są dostępne na magazynie (\`stan > 0\`) i kosztują mniej niż \`1000\`.
   Wynik posortuj rosnąco według ceny.

2. **Zapytanie 2 (JOIN + GROUP BY):**
   Dla każdej kategorii wypisz: nazwę kategorii (\`kategorie.nazwa\`), liczbę przypisanych
   do niej produktów oraz średnią cenę produktu zaokrągloną do 2 miejsc po przecinku
   (\`ROUND(AVG(...), 2)\`). Posortuj alfabetycznie według nazwy kategorii.

3. **Zapytanie 3 (INSERT):**
   Dodaj do tabeli \`produkty\` nowy rekord:
   - \`kategoria_id\`: \`3\` (Dyski SSD),
   - \`nazwa\`: \`'SSD SATA 512GB'\`,
   - \`producent\`: \`'Crucial'\`,
   - \`cena\`: \`159.00\`,
   - \`stan\`: \`20\`.

4. **Zapytanie 4 (UPDATE):**
   Obniż o 10% cenę wszystkich produktów należących do kategorii \`Monitory\`
   (\`kategoria_id = 4\`), zaokrąglając nową cenę do 2 miejsc po przecinku.

### Wskazówka

Każde polecenie zakończ średnikiem (\`;\`) i zachowaj kolejność 1 -> 4 — testy
automatyczne sprawdzają wynik zapytań 1 i 2 oraz stan bazy po wykonaniu całego pliku.
`;

const autoTests = [
  {
    id: "sql-plik",
    name: "Plik kwerendy.sql ma tresc",
    type: "file_not_empty",
    file: "kwerendy.sql",
    points: 1,
  },
  {
    id: "sql-q1",
    name: "Zapytanie 1: dostepne produkty ponizej 1000 zl posortowane po cenie",
    type: "sql_query_result",
    file: "kwerendy.sql",
    schemaFile: "baza.sql",
    statementIndex: 1,
    expectedSql:
      "SELECT nazwa, producent, cena FROM produkty WHERE stan > 0 AND cena < 1000 ORDER BY cena ASC",
    ordered: true,
    checkColumns: false,
    points: 1,
  },
  {
    id: "sql-q2",
    name: "Zapytanie 2: liczba produktow i srednia cena w kazdej kategorii",
    type: "sql_query_result",
    file: "kwerendy.sql",
    schemaFile: "baza.sql",
    statementIndex: 2,
    expectedSql:
      "SELECT k.nazwa, COUNT(p.id), ROUND(AVG(p.cena), 2) FROM kategorie k JOIN produkty p ON p.kategoria_id = k.id GROUP BY k.nazwa ORDER BY k.nazwa ASC",
    ordered: true,
    checkColumns: false,
    points: 1,
  },
  {
    id: "sql-q2-join",
    name: "Zapytanie 2 laczy tabele przez JOIN",
    type: "source_matches",
    file: "kwerendy.sql",
    mode: "regex",
    value: "\\bJOIN\\b",
    ignoreCase: true,
    points: 1,
  },
  {
    id: "sql-q3-insert",
    name: "Zapytanie 3: dodano produkt SSD SATA 512GB firmy Crucial",
    type: "sql_db_state",
    file: "kwerendy.sql",
    schemaFile: "baza.sql",
    checkSql:
      "SELECT COUNT(*) FROM produkty WHERE kategoria_id = 3 AND nazwa = 'SSD SATA 512GB' AND producent = 'Crucial' AND cena = 159 AND stan = 20",
    expected: "1",
    points: 1,
  },
  {
    id: "sql-q4-update",
    name: "Zapytanie 4: cena Monitora 27 IPS obnizona o 10% (899.1)",
    type: "sql_db_state",
    file: "kwerendy.sql",
    schemaFile: "baza.sql",
    checkSql: "SELECT ROUND(cena, 2) FROM produkty WHERE id = 7",
    expected: "899.1",
    points: 1,
  },
  {
    id: "sql-q4-inne-bez-zmian",
    name: "Zapytanie 4 nie zmienilo cen w innych kategoriach",
    type: "sql_db_state",
    file: "kwerendy.sql",
    schemaFile: "baza.sql",
    checkSql: "SELECT ROUND(cena, 2) FROM produkty WHERE id = 1",
    expected: "899",
    points: 1,
  },
];

const manualCriteria = [
  {
    id: "sql-k-czytelnosc",
    name: "Czytelne formatowanie i komentarze przy zapytaniach",
    description: "Slowa kluczowe, wciecia i wyrazny podzial na 4 kwerendy.",
    points: 1,
  },
  {
    id: "sql-k-aliasy",
    name: "Sensowne aliasy kolumn agregujacych w zapytaniu 2",
    description: "Kolumny z COUNT i AVG maja czytelne aliasy przez AS.",
    points: 1,
  },
];

export const TASK = {
  title: "Kwerendy SQL: Sklep komputerowy (INF.03)",
  summary: "SELECT z filtrem i sortowaniem, JOIN z GROUP BY, INSERT oraz UPDATE na bazie sklepu.",
  content_md: CONTENT_MD,
  runtime: "sql",
  default_minutes: 45,
  allow_new_files: false,
  student_can_run_tests: true,
  files: [
    { name: "kwerendy.sql", content: START_KWERENDY },
    { name: "baza.sql", content: BAZA_SQL },
  ],
  reference_files: [
    { name: "kwerendy.sql", content: REF_KWERENDY },
    { name: "baza.sql", content: BAZA_SQL },
  ],
  auto_tests: autoTests,
  manual_criteria: manualCriteria,
};

const sqlStr = (v) => "'" + String(v).replace(/'/g, "''") + "'";
const sqlJson = (v) => sqlStr(JSON.stringify(v, null, 2)) + "::jsonb";

const sql = `-- =============================================================================
-- 054_praktyka_sql_zadanie.sql — zadanie praktyczne „${TASK.title}"
--
-- Uruchom po 053_praktyka_sql.sql.
--
-- PLIK JEST GENEROWANY — nie edytuj go ręcznie.
-- Źródło: scripts/praktyka/sql-sklep.mjs → node scripts/praktyka/sql-sklep.mjs
--
-- ${TASK.auto_tests.length} testów automatycznych + ${TASK.manual_criteria.length} kryteria ręczne (ocena 0/1).
-- =============================================================================

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'practical_tasks_runtime_check'
      and pg_get_constraintdef(oid) like '%sql%'
  ) then
    raise exception 'Brakuje migracji 053_praktyka_sql.sql — uruchom ją przed 054.';
  end if;
end $$;

insert into practical_tasks (
  title, summary, content_md, files, reference_files, auto_tests, manual_criteria,
  default_minutes, allow_new_files, student_can_run_tests, runtime, is_ready
)
select
  ${sqlStr(TASK.title)},
  ${sqlStr(TASK.summary)},
  ${sqlStr(TASK.content_md)},
  ${sqlJson(TASK.files)},
  ${sqlJson(TASK.reference_files)},
  ${sqlJson(TASK.auto_tests)},
  ${sqlJson(TASK.manual_criteria)},
  ${TASK.default_minutes},
  ${TASK.allow_new_files},
  ${TASK.student_can_run_tests},
  'sql',
  true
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
  runtime = 'sql',
  is_ready = true,
  updated_at = now()
where title = ${sqlStr(TASK.title)};
`;

const out = join(root, "supabase", "054_praktyka_sql_zadanie.sql");
mkdirSync(dirname(out), { recursive: true });
writeFileSync(out, sql);
console.log(
  `supabase/054_praktyka_sql_zadanie.sql — ${TASK.auto_tests.length} testow + ${TASK.manual_criteria.length} kryteria`,
);
