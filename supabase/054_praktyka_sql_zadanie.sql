-- =============================================================================
-- 054_praktyka_sql_zadanie.sql — zadanie praktyczne „Kwerendy SQL: Sklep komputerowy (INF.03)"
--
-- Uruchom po 053_praktyka_sql.sql.
--
-- PLIK JEST GENEROWANY — nie edytuj go ręcznie.
-- Źródło: scripts/praktyka/sql-sklep.mjs → node scripts/praktyka/sql-sklep.mjs
--
-- 7 testów automatycznych + 2 kryteria ręczne (ocena 0/1).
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
  'Kwerendy SQL: Sklep komputerowy (INF.03)',
  'SELECT z filtrem i sortowaniem, JOIN z GROUP BY, INSERT oraz UPDATE na bazie sklepu.',
  '## Kwerendy SQL: Sklep komputerowy (INF.03)

Czas: **45 minut**. Pracujesz w pliku `kwerendy.sql`. Plik `baza.sql` zawiera
strukturę oraz dane startowe sklepu komputerowego (tabele `kategorie`, `produkty`,
`zamowienia`) i jest tylko do podglądu.

### Polecenia (zapisz kolejno 4 zapytania w pliku `kwerendy.sql`)

1. **Zapytanie 1 (SELECT z filtrem i sortowaniem):**
   Wybierz kolumny `nazwa`, `producent` oraz `cena` z tabeli `produkty` dla wszystkich
   towarów, które są dostępne na magazynie (`stan > 0`) i kosztują mniej niż `1000`.
   Wynik posortuj rosnąco według ceny.

2. **Zapytanie 2 (JOIN + GROUP BY):**
   Dla każdej kategorii wypisz: nazwę kategorii (`kategorie.nazwa`), liczbę przypisanych
   do niej produktów oraz średnią cenę produktu zaokrągloną do 2 miejsc po przecinku
   (`ROUND(AVG(...), 2)`). Posortuj alfabetycznie według nazwy kategorii.

3. **Zapytanie 3 (INSERT):**
   Dodaj do tabeli `produkty` nowy rekord:
   - `kategoria_id`: `3` (Dyski SSD),
   - `nazwa`: `''SSD SATA 512GB''`,
   - `producent`: `''Crucial''`,
   - `cena`: `159.00`,
   - `stan`: `20`.

4. **Zapytanie 4 (UPDATE):**
   Obniż o 10% cenę wszystkich produktów należących do kategorii `Monitory`
   (`kategoria_id = 4`), zaokrąglając nową cenę do 2 miejsc po przecinku.

### Wskazówka

Każde polecenie zakończ średnikiem (`;`) i zachowaj kolejność 1 -> 4 — testy
automatyczne sprawdzają wynik zapytań 1 i 2 oraz stan bazy po wykonaniu całego pliku.
',
  '[
  {
    "name": "kwerendy.sql",
    "content": "-- Wpisz poniżej 4 kwerendy oddzielone średnikami, dokładnie w kolejności z arkusza.\n-- Bazę możesz podejrzeć w zakładce „Schemat bazy” w panelu wyników po prawej.\n\n-- Zapytanie 1:\n\n\n-- Zapytanie 2:\n\n\n-- Zapytanie 3:\n\n\n-- Zapytanie 4:\n"
  },
  {
    "name": "baza.sql",
    "content": "-- Zrzut bazy danych: sklep_komputerowy (MariaDB / INF.03)\nSET SQL_MODE = \"NO_AUTO_VALUE_ON_ZERO\";\nSTART TRANSACTION;\nSET time_zone = \"+00:00\";\n\nCREATE TABLE `kategorie` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `nazwa` varchar(60) NOT NULL,\n  PRIMARY KEY (`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `kategorie` (`id`, `nazwa`) VALUES\n(1, ''Procesory''),\n(2, ''Karty graficzne''),\n(3, ''Dyski SSD''),\n(4, ''Monitory'');\n\nCREATE TABLE `produkty` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `kategoria_id` int(11) UNSIGNED NOT NULL,\n  `nazwa` varchar(120) NOT NULL,\n  `producent` varchar(60) NOT NULL,\n  `cena` decimal(10,2) NOT NULL,\n  `stan` int(11) NOT NULL DEFAULT 0,\n  PRIMARY KEY (`id`),\n  KEY `idx_kategoria` (`kategoria_id`),\n  FOREIGN KEY (`kategoria_id`) REFERENCES `kategorie`(`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `produkty` (`id`, `kategoria_id`, `nazwa`, `producent`, `cena`, `stan`) VALUES\n(1, 1, ''Ryzen 5 7600'', ''AMD'', 899.00, 12),\n(2, 1, ''Core i5-14400F'', ''Intel'', 849.00, 8),\n(3, 2, ''GeForce RTX 4060'', ''NVIDIA'', 1399.00, 5),\n(4, 2, ''Radeon RX 7600'', ''AMD'', 1199.00, 0),\n(5, 3, ''SSD NVMe 1TB'', ''Kingston'', 269.00, 25),\n(6, 3, ''SSD NVMe 2TB'', ''Samsung'', 549.00, 14),\n(7, 4, ''Monitor 27 IPS'', ''Dell'', 999.00, 6),\n(8, 4, ''Monitor 24 VA'', ''AOC'', 529.00, 11);\n\nCREATE TABLE `zamowienia` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `produkt_id` int(11) UNSIGNED NOT NULL,\n  `klient` varchar(80) NOT NULL,\n  `ilosc` int(11) NOT NULL,\n  `data_zamowienia` date NOT NULL,\n  PRIMARY KEY (`id`),\n  FOREIGN KEY (`produkt_id`) REFERENCES `produkty`(`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `zamowienia` (`id`, `produkt_id`, `klient`, `ilosc`, `data_zamowienia`) VALUES\n(1, 1, ''Anna Nowak'', 1, ''2026-03-10''),\n(2, 5, ''Piotr Kowalski'', 2, ''2026-03-12''),\n(3, 3, ''Anna Nowak'', 1, ''2026-04-02''),\n(4, 8, ''Marek Zielinski'', 2, ''2026-04-15''),\n(5, 6, ''Katarzyna Lis'', 1, ''2026-05-01'');\n\nCOMMIT;\n"
  }
]'::jsonb,
  '[
  {
    "name": "kwerendy.sql",
    "content": "-- Zapytanie 1: dostępne produkty poniżej 1000 zł, posortowane rosnąco po cenie\nSELECT nazwa, producent, cena\nFROM produkty\nWHERE stan > 0 AND cena < 1000\nORDER BY cena ASC;\n\n-- Zapytanie 2: liczba produktów i średnia cena (zaokrąglona do 2 miejsc) w każdej kategorii\nSELECT k.nazwa, COUNT(p.id) AS liczba_produktow, ROUND(AVG(p.cena), 2) AS srednia_cena\nFROM kategorie k\nJOIN produkty p ON p.kategoria_id = k.id\nGROUP BY k.nazwa\nORDER BY k.nazwa ASC;\n\n-- Zapytanie 3: dodanie nowego produktu\nINSERT INTO produkty (kategoria_id, nazwa, producent, cena, stan)\nVALUES (3, ''SSD SATA 512GB'', ''Crucial'', 159.00, 20);\n\n-- Zapytanie 4: obniżka ceny monitorów o 10% (kategoria_id = 4)\nUPDATE produkty\nSET cena = ROUND(cena * 0.9, 2)\nWHERE kategoria_id = 4;\n"
  },
  {
    "name": "baza.sql",
    "content": "-- Zrzut bazy danych: sklep_komputerowy (MariaDB / INF.03)\nSET SQL_MODE = \"NO_AUTO_VALUE_ON_ZERO\";\nSTART TRANSACTION;\nSET time_zone = \"+00:00\";\n\nCREATE TABLE `kategorie` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `nazwa` varchar(60) NOT NULL,\n  PRIMARY KEY (`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `kategorie` (`id`, `nazwa`) VALUES\n(1, ''Procesory''),\n(2, ''Karty graficzne''),\n(3, ''Dyski SSD''),\n(4, ''Monitory'');\n\nCREATE TABLE `produkty` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `kategoria_id` int(11) UNSIGNED NOT NULL,\n  `nazwa` varchar(120) NOT NULL,\n  `producent` varchar(60) NOT NULL,\n  `cena` decimal(10,2) NOT NULL,\n  `stan` int(11) NOT NULL DEFAULT 0,\n  PRIMARY KEY (`id`),\n  KEY `idx_kategoria` (`kategoria_id`),\n  FOREIGN KEY (`kategoria_id`) REFERENCES `kategorie`(`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `produkty` (`id`, `kategoria_id`, `nazwa`, `producent`, `cena`, `stan`) VALUES\n(1, 1, ''Ryzen 5 7600'', ''AMD'', 899.00, 12),\n(2, 1, ''Core i5-14400F'', ''Intel'', 849.00, 8),\n(3, 2, ''GeForce RTX 4060'', ''NVIDIA'', 1399.00, 5),\n(4, 2, ''Radeon RX 7600'', ''AMD'', 1199.00, 0),\n(5, 3, ''SSD NVMe 1TB'', ''Kingston'', 269.00, 25),\n(6, 3, ''SSD NVMe 2TB'', ''Samsung'', 549.00, 14),\n(7, 4, ''Monitor 27 IPS'', ''Dell'', 999.00, 6),\n(8, 4, ''Monitor 24 VA'', ''AOC'', 529.00, 11);\n\nCREATE TABLE `zamowienia` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `produkt_id` int(11) UNSIGNED NOT NULL,\n  `klient` varchar(80) NOT NULL,\n  `ilosc` int(11) NOT NULL,\n  `data_zamowienia` date NOT NULL,\n  PRIMARY KEY (`id`),\n  FOREIGN KEY (`produkt_id`) REFERENCES `produkty`(`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `zamowienia` (`id`, `produkt_id`, `klient`, `ilosc`, `data_zamowienia`) VALUES\n(1, 1, ''Anna Nowak'', 1, ''2026-03-10''),\n(2, 5, ''Piotr Kowalski'', 2, ''2026-03-12''),\n(3, 3, ''Anna Nowak'', 1, ''2026-04-02''),\n(4, 8, ''Marek Zielinski'', 2, ''2026-04-15''),\n(5, 6, ''Katarzyna Lis'', 1, ''2026-05-01'');\n\nCOMMIT;\n"
  }
]'::jsonb,
  '[
  {
    "id": "sql-plik",
    "name": "Plik kwerendy.sql ma tresc",
    "type": "file_not_empty",
    "file": "kwerendy.sql",
    "points": 1
  },
  {
    "id": "sql-q1",
    "name": "Zapytanie 1: dostepne produkty ponizej 1000 zl posortowane po cenie",
    "type": "sql_query_result",
    "file": "kwerendy.sql",
    "schemaFile": "baza.sql",
    "statementIndex": 1,
    "expectedSql": "SELECT nazwa, producent, cena FROM produkty WHERE stan > 0 AND cena < 1000 ORDER BY cena ASC",
    "ordered": true,
    "checkColumns": false,
    "points": 1
  },
  {
    "id": "sql-q2",
    "name": "Zapytanie 2: liczba produktow i srednia cena w kazdej kategorii",
    "type": "sql_query_result",
    "file": "kwerendy.sql",
    "schemaFile": "baza.sql",
    "statementIndex": 2,
    "expectedSql": "SELECT k.nazwa, COUNT(p.id), ROUND(AVG(p.cena), 2) FROM kategorie k JOIN produkty p ON p.kategoria_id = k.id GROUP BY k.nazwa ORDER BY k.nazwa ASC",
    "ordered": true,
    "checkColumns": false,
    "points": 1
  },
  {
    "id": "sql-q2-join",
    "name": "Zapytanie 2 laczy tabele przez JOIN",
    "type": "source_matches",
    "file": "kwerendy.sql",
    "mode": "regex",
    "value": "\\bJOIN\\b",
    "ignoreCase": true,
    "points": 1
  },
  {
    "id": "sql-q3-insert",
    "name": "Zapytanie 3: dodano produkt SSD SATA 512GB firmy Crucial",
    "type": "sql_db_state",
    "file": "kwerendy.sql",
    "schemaFile": "baza.sql",
    "checkSql": "SELECT COUNT(*) FROM produkty WHERE kategoria_id = 3 AND nazwa = ''SSD SATA 512GB'' AND producent = ''Crucial'' AND cena = 159 AND stan = 20",
    "expected": "1",
    "points": 1
  },
  {
    "id": "sql-q4-update",
    "name": "Zapytanie 4: cena Monitora 27 IPS obnizona o 10% (899.1)",
    "type": "sql_db_state",
    "file": "kwerendy.sql",
    "schemaFile": "baza.sql",
    "checkSql": "SELECT ROUND(cena, 2) FROM produkty WHERE id = 7",
    "expected": "899.1",
    "points": 1
  },
  {
    "id": "sql-q4-inne-bez-zmian",
    "name": "Zapytanie 4 nie zmienilo cen w innych kategoriach",
    "type": "sql_db_state",
    "file": "kwerendy.sql",
    "schemaFile": "baza.sql",
    "checkSql": "SELECT ROUND(cena, 2) FROM produkty WHERE id = 1",
    "expected": "899",
    "points": 1
  }
]'::jsonb,
  '[
  {
    "id": "sql-k-czytelnosc",
    "name": "Czytelne formatowanie i komentarze przy zapytaniach",
    "description": "Slowa kluczowe, wciecia i wyrazny podzial na 4 kwerendy.",
    "points": 1
  },
  {
    "id": "sql-k-aliasy",
    "name": "Sensowne aliasy kolumn agregujacych w zapytaniu 2",
    "description": "Kolumny z COUNT i AVG maja czytelne aliasy przez AS.",
    "points": 1
  }
]'::jsonb,
  45,
  false,
  true,
  'sql',
  true
where not exists (select 1 from practical_tasks where title = 'Kwerendy SQL: Sklep komputerowy (INF.03)');

update practical_tasks set
  summary = 'SELECT z filtrem i sortowaniem, JOIN z GROUP BY, INSERT oraz UPDATE na bazie sklepu.',
  content_md = '## Kwerendy SQL: Sklep komputerowy (INF.03)

Czas: **45 minut**. Pracujesz w pliku `kwerendy.sql`. Plik `baza.sql` zawiera
strukturę oraz dane startowe sklepu komputerowego (tabele `kategorie`, `produkty`,
`zamowienia`) i jest tylko do podglądu.

### Polecenia (zapisz kolejno 4 zapytania w pliku `kwerendy.sql`)

1. **Zapytanie 1 (SELECT z filtrem i sortowaniem):**
   Wybierz kolumny `nazwa`, `producent` oraz `cena` z tabeli `produkty` dla wszystkich
   towarów, które są dostępne na magazynie (`stan > 0`) i kosztują mniej niż `1000`.
   Wynik posortuj rosnąco według ceny.

2. **Zapytanie 2 (JOIN + GROUP BY):**
   Dla każdej kategorii wypisz: nazwę kategorii (`kategorie.nazwa`), liczbę przypisanych
   do niej produktów oraz średnią cenę produktu zaokrągloną do 2 miejsc po przecinku
   (`ROUND(AVG(...), 2)`). Posortuj alfabetycznie według nazwy kategorii.

3. **Zapytanie 3 (INSERT):**
   Dodaj do tabeli `produkty` nowy rekord:
   - `kategoria_id`: `3` (Dyski SSD),
   - `nazwa`: `''SSD SATA 512GB''`,
   - `producent`: `''Crucial''`,
   - `cena`: `159.00`,
   - `stan`: `20`.

4. **Zapytanie 4 (UPDATE):**
   Obniż o 10% cenę wszystkich produktów należących do kategorii `Monitory`
   (`kategoria_id = 4`), zaokrąglając nową cenę do 2 miejsc po przecinku.

### Wskazówka

Każde polecenie zakończ średnikiem (`;`) i zachowaj kolejność 1 -> 4 — testy
automatyczne sprawdzają wynik zapytań 1 i 2 oraz stan bazy po wykonaniu całego pliku.
',
  files = '[
  {
    "name": "kwerendy.sql",
    "content": "-- Wpisz poniżej 4 kwerendy oddzielone średnikami, dokładnie w kolejności z arkusza.\n-- Bazę możesz podejrzeć w zakładce „Schemat bazy” w panelu wyników po prawej.\n\n-- Zapytanie 1:\n\n\n-- Zapytanie 2:\n\n\n-- Zapytanie 3:\n\n\n-- Zapytanie 4:\n"
  },
  {
    "name": "baza.sql",
    "content": "-- Zrzut bazy danych: sklep_komputerowy (MariaDB / INF.03)\nSET SQL_MODE = \"NO_AUTO_VALUE_ON_ZERO\";\nSTART TRANSACTION;\nSET time_zone = \"+00:00\";\n\nCREATE TABLE `kategorie` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `nazwa` varchar(60) NOT NULL,\n  PRIMARY KEY (`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `kategorie` (`id`, `nazwa`) VALUES\n(1, ''Procesory''),\n(2, ''Karty graficzne''),\n(3, ''Dyski SSD''),\n(4, ''Monitory'');\n\nCREATE TABLE `produkty` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `kategoria_id` int(11) UNSIGNED NOT NULL,\n  `nazwa` varchar(120) NOT NULL,\n  `producent` varchar(60) NOT NULL,\n  `cena` decimal(10,2) NOT NULL,\n  `stan` int(11) NOT NULL DEFAULT 0,\n  PRIMARY KEY (`id`),\n  KEY `idx_kategoria` (`kategoria_id`),\n  FOREIGN KEY (`kategoria_id`) REFERENCES `kategorie`(`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `produkty` (`id`, `kategoria_id`, `nazwa`, `producent`, `cena`, `stan`) VALUES\n(1, 1, ''Ryzen 5 7600'', ''AMD'', 899.00, 12),\n(2, 1, ''Core i5-14400F'', ''Intel'', 849.00, 8),\n(3, 2, ''GeForce RTX 4060'', ''NVIDIA'', 1399.00, 5),\n(4, 2, ''Radeon RX 7600'', ''AMD'', 1199.00, 0),\n(5, 3, ''SSD NVMe 1TB'', ''Kingston'', 269.00, 25),\n(6, 3, ''SSD NVMe 2TB'', ''Samsung'', 549.00, 14),\n(7, 4, ''Monitor 27 IPS'', ''Dell'', 999.00, 6),\n(8, 4, ''Monitor 24 VA'', ''AOC'', 529.00, 11);\n\nCREATE TABLE `zamowienia` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `produkt_id` int(11) UNSIGNED NOT NULL,\n  `klient` varchar(80) NOT NULL,\n  `ilosc` int(11) NOT NULL,\n  `data_zamowienia` date NOT NULL,\n  PRIMARY KEY (`id`),\n  FOREIGN KEY (`produkt_id`) REFERENCES `produkty`(`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `zamowienia` (`id`, `produkt_id`, `klient`, `ilosc`, `data_zamowienia`) VALUES\n(1, 1, ''Anna Nowak'', 1, ''2026-03-10''),\n(2, 5, ''Piotr Kowalski'', 2, ''2026-03-12''),\n(3, 3, ''Anna Nowak'', 1, ''2026-04-02''),\n(4, 8, ''Marek Zielinski'', 2, ''2026-04-15''),\n(5, 6, ''Katarzyna Lis'', 1, ''2026-05-01'');\n\nCOMMIT;\n"
  }
]'::jsonb,
  reference_files = '[
  {
    "name": "kwerendy.sql",
    "content": "-- Zapytanie 1: dostępne produkty poniżej 1000 zł, posortowane rosnąco po cenie\nSELECT nazwa, producent, cena\nFROM produkty\nWHERE stan > 0 AND cena < 1000\nORDER BY cena ASC;\n\n-- Zapytanie 2: liczba produktów i średnia cena (zaokrąglona do 2 miejsc) w każdej kategorii\nSELECT k.nazwa, COUNT(p.id) AS liczba_produktow, ROUND(AVG(p.cena), 2) AS srednia_cena\nFROM kategorie k\nJOIN produkty p ON p.kategoria_id = k.id\nGROUP BY k.nazwa\nORDER BY k.nazwa ASC;\n\n-- Zapytanie 3: dodanie nowego produktu\nINSERT INTO produkty (kategoria_id, nazwa, producent, cena, stan)\nVALUES (3, ''SSD SATA 512GB'', ''Crucial'', 159.00, 20);\n\n-- Zapytanie 4: obniżka ceny monitorów o 10% (kategoria_id = 4)\nUPDATE produkty\nSET cena = ROUND(cena * 0.9, 2)\nWHERE kategoria_id = 4;\n"
  },
  {
    "name": "baza.sql",
    "content": "-- Zrzut bazy danych: sklep_komputerowy (MariaDB / INF.03)\nSET SQL_MODE = \"NO_AUTO_VALUE_ON_ZERO\";\nSTART TRANSACTION;\nSET time_zone = \"+00:00\";\n\nCREATE TABLE `kategorie` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `nazwa` varchar(60) NOT NULL,\n  PRIMARY KEY (`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `kategorie` (`id`, `nazwa`) VALUES\n(1, ''Procesory''),\n(2, ''Karty graficzne''),\n(3, ''Dyski SSD''),\n(4, ''Monitory'');\n\nCREATE TABLE `produkty` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `kategoria_id` int(11) UNSIGNED NOT NULL,\n  `nazwa` varchar(120) NOT NULL,\n  `producent` varchar(60) NOT NULL,\n  `cena` decimal(10,2) NOT NULL,\n  `stan` int(11) NOT NULL DEFAULT 0,\n  PRIMARY KEY (`id`),\n  KEY `idx_kategoria` (`kategoria_id`),\n  FOREIGN KEY (`kategoria_id`) REFERENCES `kategorie`(`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `produkty` (`id`, `kategoria_id`, `nazwa`, `producent`, `cena`, `stan`) VALUES\n(1, 1, ''Ryzen 5 7600'', ''AMD'', 899.00, 12),\n(2, 1, ''Core i5-14400F'', ''Intel'', 849.00, 8),\n(3, 2, ''GeForce RTX 4060'', ''NVIDIA'', 1399.00, 5),\n(4, 2, ''Radeon RX 7600'', ''AMD'', 1199.00, 0),\n(5, 3, ''SSD NVMe 1TB'', ''Kingston'', 269.00, 25),\n(6, 3, ''SSD NVMe 2TB'', ''Samsung'', 549.00, 14),\n(7, 4, ''Monitor 27 IPS'', ''Dell'', 999.00, 6),\n(8, 4, ''Monitor 24 VA'', ''AOC'', 529.00, 11);\n\nCREATE TABLE `zamowienia` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `produkt_id` int(11) UNSIGNED NOT NULL,\n  `klient` varchar(80) NOT NULL,\n  `ilosc` int(11) NOT NULL,\n  `data_zamowienia` date NOT NULL,\n  PRIMARY KEY (`id`),\n  FOREIGN KEY (`produkt_id`) REFERENCES `produkty`(`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `zamowienia` (`id`, `produkt_id`, `klient`, `ilosc`, `data_zamowienia`) VALUES\n(1, 1, ''Anna Nowak'', 1, ''2026-03-10''),\n(2, 5, ''Piotr Kowalski'', 2, ''2026-03-12''),\n(3, 3, ''Anna Nowak'', 1, ''2026-04-02''),\n(4, 8, ''Marek Zielinski'', 2, ''2026-04-15''),\n(5, 6, ''Katarzyna Lis'', 1, ''2026-05-01'');\n\nCOMMIT;\n"
  }
]'::jsonb,
  auto_tests = '[
  {
    "id": "sql-plik",
    "name": "Plik kwerendy.sql ma tresc",
    "type": "file_not_empty",
    "file": "kwerendy.sql",
    "points": 1
  },
  {
    "id": "sql-q1",
    "name": "Zapytanie 1: dostepne produkty ponizej 1000 zl posortowane po cenie",
    "type": "sql_query_result",
    "file": "kwerendy.sql",
    "schemaFile": "baza.sql",
    "statementIndex": 1,
    "expectedSql": "SELECT nazwa, producent, cena FROM produkty WHERE stan > 0 AND cena < 1000 ORDER BY cena ASC",
    "ordered": true,
    "checkColumns": false,
    "points": 1
  },
  {
    "id": "sql-q2",
    "name": "Zapytanie 2: liczba produktow i srednia cena w kazdej kategorii",
    "type": "sql_query_result",
    "file": "kwerendy.sql",
    "schemaFile": "baza.sql",
    "statementIndex": 2,
    "expectedSql": "SELECT k.nazwa, COUNT(p.id), ROUND(AVG(p.cena), 2) FROM kategorie k JOIN produkty p ON p.kategoria_id = k.id GROUP BY k.nazwa ORDER BY k.nazwa ASC",
    "ordered": true,
    "checkColumns": false,
    "points": 1
  },
  {
    "id": "sql-q2-join",
    "name": "Zapytanie 2 laczy tabele przez JOIN",
    "type": "source_matches",
    "file": "kwerendy.sql",
    "mode": "regex",
    "value": "\\bJOIN\\b",
    "ignoreCase": true,
    "points": 1
  },
  {
    "id": "sql-q3-insert",
    "name": "Zapytanie 3: dodano produkt SSD SATA 512GB firmy Crucial",
    "type": "sql_db_state",
    "file": "kwerendy.sql",
    "schemaFile": "baza.sql",
    "checkSql": "SELECT COUNT(*) FROM produkty WHERE kategoria_id = 3 AND nazwa = ''SSD SATA 512GB'' AND producent = ''Crucial'' AND cena = 159 AND stan = 20",
    "expected": "1",
    "points": 1
  },
  {
    "id": "sql-q4-update",
    "name": "Zapytanie 4: cena Monitora 27 IPS obnizona o 10% (899.1)",
    "type": "sql_db_state",
    "file": "kwerendy.sql",
    "schemaFile": "baza.sql",
    "checkSql": "SELECT ROUND(cena, 2) FROM produkty WHERE id = 7",
    "expected": "899.1",
    "points": 1
  },
  {
    "id": "sql-q4-inne-bez-zmian",
    "name": "Zapytanie 4 nie zmienilo cen w innych kategoriach",
    "type": "sql_db_state",
    "file": "kwerendy.sql",
    "schemaFile": "baza.sql",
    "checkSql": "SELECT ROUND(cena, 2) FROM produkty WHERE id = 1",
    "expected": "899",
    "points": 1
  }
]'::jsonb,
  manual_criteria = '[
  {
    "id": "sql-k-czytelnosc",
    "name": "Czytelne formatowanie i komentarze przy zapytaniach",
    "description": "Slowa kluczowe, wciecia i wyrazny podzial na 4 kwerendy.",
    "points": 1
  },
  {
    "id": "sql-k-aliasy",
    "name": "Sensowne aliasy kolumn agregujacych w zapytaniu 2",
    "description": "Kolumny z COUNT i AVG maja czytelne aliasy przez AS.",
    "points": 1
  }
]'::jsonb,
  default_minutes = 45,
  allow_new_files = false,
  student_can_run_tests = true,
  runtime = 'sql',
  is_ready = true,
  updated_at = now()
where title = 'Kwerendy SQL: Sklep komputerowy (INF.03)';
