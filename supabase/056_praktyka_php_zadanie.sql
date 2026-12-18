-- =============================================================================
-- 056_praktyka_php_zadanie.sql — wzorcowe zadanie PHP + MySQL (INF.03)
--
-- Wygenerowane przez: node scripts/praktyka/php-biblioteka.mjs
-- Uruchom po 055_praktyka_php.sql.
-- Idempotentne: ponowne uruchomienie aktualizuje definicję bez duplikowania wiersza.
-- =============================================================================

do $$
declare
  v_title text := $title$Katalog książek z formularzem (PHP + MySQL, INF.03)$title$;
  v_summary text := $summary$Połączenie PHP + mysqli z bazą biblioteka: lista autorów, filtrowanie GET i dodawanie książek formularzem POST.$summary$;
  v_content text := $md$## Zadanie: Katalog książek z formularzem (PHP + MySQL, INF.03)

**Czas na wykonanie:** 60 minut.  
**Pliki w projekcie:** `index.php` (do uzupełnienia), `styl.css` (gotowy), `baza.sql` (baza startowa — tylko do podglądu).

Twoim zadaniem jest uzupełnienie strony **`index.php`** o trzy skrypty PHP korzystające z rozszerzenia **`mysqli`** i bazy danych `biblioteka` (tabele `autorzy` oraz `ksiazki`).

### Wymagania dla skryptów PHP

1. **Połączenie z bazą:** połącz się z bazą danych przez `mysqli_connect("localhost", "root", "", "biblioteka")` i na końcu strony zamknij połączenie przez `mysqli_close(...)`.
2. **Skrypt 1 — lista autorów w formularzu:**
   - Wewnątrz elementu `<select name="autor_id">` wygeneruj elementy `<option value="ID">Imię Nazwisko</option>` dla wszystkich autorów z tabeli `autorzy` (posortowanych alfabetycznie po nazwisku).
3. **Skrypt 2 — obsługa formularza `POST` (dodawanie książki):**
   - Po wysłaniu formularza metodą `POST` z polami `tytul`, `autor_id` i `rok` sprawdź, czy dane są poprawne (niepusty tytuł, dodatni `autor_id`, rok w przedziale 1400–2100).
   - Dopisz nową książkę do tabeli `ksiazki` i wyświetl krótki komunikat potwierdzający (np. zawierający dodany tytuł).
4. **Skrypt 3 — tabela książek i filtrowanie `GET`:**
   - Wewnątrz `<tbody>` wyświetl wiersze `<tr><td>tytuł</td><td>imię i nazwisko autora</td><td>rok</td></tr>` pobierane z połączenia tabel `ksiazki` i `autorzy`.
   - Jeśli przekazano parametr `$_GET['szukaj']`, wyświetl wyłącznie książki, których tytuł zawiera podany fragment tekstu.

### Podpowiedź

- Kliknij **▶ Uruchom PHP** w panelu po prawej, aby uruchomić stronę.
- Możesz na żywo wysyłać formularz dodawania i filtrowania, a następnie przełączyć zakładkę na **Stan bazy**, żeby sprawdzić, czy nowy rekord trafił do tabeli `ksiazki`.
$md$;
  v_files jsonb := $files$[
  {
    "name": "index.php",
    "content": "<!DOCTYPE html>\n<html lang=\"pl\">\n<head>\n  <meta charset=\"UTF-8\">\n  <title>Katalog książek — biblioteka</title>\n  <link rel=\"stylesheet\" href=\"styl.css\">\n</head>\n<body>\n  <header>\n    <h1>Katalog książek biblioteki</h1>\n  </header>\n\n  <main>\n    <section class=\"panel\">\n      <h2>Dodaj nową książkę</h2>\n      <form method=\"post\" action=\"index.php\" class=\"form-grid\">\n        <label>\n          Tytuł książki\n          <input type=\"text\" name=\"tytul\" required>\n        </label>\n        <label>\n          Autor\n          <select name=\"autor_id\" required>\n            <!-- Skrypt 1: wstaw opcje <option value=\"ID\">Imię Nazwisko</option> z tabeli autorzy -->\n          </select>\n        </label>\n        <label>\n          Rok wydania\n          <input type=\"number\" name=\"rok\" min=\"1400\" max=\"2100\" required>\n        </label>\n        <button type=\"submit\">Dodaj książkę</button>\n      </form>\n      <!-- Skrypt 2: obsłuż formularz POST (INSERT INTO ksiazki) i wypisz komunikat -->\n    </section>\n\n    <section class=\"panel\">\n      <h2>Lista książek</h2>\n      <form method=\"get\" action=\"index.php\" class=\"form-grid\">\n        <label>\n          Szukaj po tytule\n          <input type=\"text\" name=\"szukaj\" value=\"<?php echo htmlspecialchars($_GET['szukaj'] ?? '', ENT_QUOTES, 'UTF-8'); ?>\">\n        </label>\n        <button type=\"submit\">Filtruj</button>\n      </form>\n\n      <table>\n        <thead>\n          <tr>\n            <th>Tytuł</th>\n            <th>Autor</th>\n            <th>Rok</th>\n          </tr>\n        </thead>\n        <tbody>\n          <!-- Skrypt 3: wypisz wiersze <tr> z tabeli ksiazki połączonej z autorzy (z uwzględnieniem $_GET['szukaj']) -->\n        </tbody>\n      </table>\n    </section>\n  </main>\n</body>\n</html>\n"
  },
  {
    "name": "styl.css",
    "content": "* {\n  box-sizing: border-box;\n}\n\nbody {\n  margin: 0;\n  font-family: system-ui, -apple-system, sans-serif;\n  background: #f4f6f9;\n  color: #1e293b;\n  line-height: 1.5;\n}\n\nheader {\n  background: #1d4ed8;\n  color: #fff;\n  padding: 1.25rem 1.5rem;\n}\n\nheader h1 {\n  margin: 0;\n  font-size: 1.5rem;\n}\n\nmain {\n  max-width: 960px;\n  margin: 1.5rem auto;\n  padding: 0 1rem;\n  display: grid;\n  gap: 1.25rem;\n}\n\n.panel {\n  background: #fff;\n  border: 1px solid #e2e8f0;\n  border-radius: 10px;\n  padding: 1rem 1.25rem;\n}\n\n.form-grid {\n  display: grid;\n  gap: 0.75rem;\n  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));\n  align-items: end;\n}\n\nlabel {\n  display: flex;\n  flex-direction: column;\n  gap: 0.25rem;\n  font-size: 0.875rem;\n  font-weight: 600;\n}\n\ninput, select, button {\n  font: inherit;\n  padding: 0.5rem 0.65rem;\n  border-radius: 6px;\n  border: 1px solid #cbd5e1;\n}\n\nbutton {\n  background: #1d4ed8;\n  color: #fff;\n  border-color: #1d4ed8;\n  cursor: pointer;\n  font-weight: 600;\n}\n\nbutton:hover {\n  background: #1e40af;\n}\n\n.komunikat {\n  margin-top: 0.75rem;\n  padding: 0.6rem 0.85rem;\n  border-radius: 6px;\n  background: #dcfce7;\n  color: #166534;\n  font-weight: 500;\n}\n\ntable {\n  width: 100%;\n  border-collapse: collapse;\n  margin-top: 0.75rem;\n}\n\nth, td {\n  border-bottom: 1px solid #e2e8f0;\n  padding: 0.6rem 0.75rem;\n  text-align: left;\n}\n\nth {\n  background: #f8fafc;\n}\n"
  },
  {
    "name": "baza.sql",
    "content": "-- Zrzut bazy danych: biblioteka (MariaDB / INF.03)\nSET SQL_MODE = \"NO_AUTO_VALUE_ON_ZERO\";\nSTART TRANSACTION;\nSET time_zone = \"+00:00\";\n\nCREATE TABLE `autorzy` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `imie` varchar(50) NOT NULL,\n  `nazwisko` varchar(60) NOT NULL,\n  PRIMARY KEY (`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `autorzy` (`id`, `imie`, `nazwisko`) VALUES\n(1, 'Bolesław', 'Prus'),\n(2, 'Adam', 'Mickiewicz'),\n(3, 'Stanisław', 'Lem'),\n(4, 'Olga', 'Tokarczuk');\n\nCREATE TABLE `ksiazki` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `autor_id` int(11) UNSIGNED NOT NULL,\n  `tytul` varchar(120) NOT NULL,\n  `rok` int(11) NOT NULL,\n  PRIMARY KEY (`id`),\n  KEY `idx_autor` (`autor_id`),\n  FOREIGN KEY (`autor_id`) REFERENCES `autorzy`(`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `ksiazki` (`id`, `autor_id`, `tytul`, `rok`) VALUES\n(1, 1, 'Lalka', 1890),\n(2, 1, 'Faraon', 1897),\n(3, 2, 'Pan Tadeusz', 1834),\n(4, 3, 'Cyberiada', 1965),\n(5, 4, 'Bieguni', 2007);\n\nCOMMIT;\n"
  }
]$files$::jsonb;
  v_ref jsonb := $ref$[
  {
    "name": "index.php",
    "content": "<?php\n$conn = mysqli_connect(\"localhost\", \"root\", \"\", \"biblioteka\");\nmysqli_set_charset($conn, \"utf8mb4\");\n\n$komunikat = \"\";\nif ($_SERVER[\"REQUEST_METHOD\"] === \"POST\") {\n    $tytul = trim($_POST[\"tytul\"] ?? \"\");\n    $autorId = (int)($_POST[\"autor_id\"] ?? 0);\n    $rok = (int)($_POST[\"rok\"] ?? 0);\n\n    if ($tytul !== \"\" && $autorId > 0 && $rok >= 1400 && $rok <= 2100) {\n        $stmt = mysqli_prepare($conn, \"INSERT INTO ksiazki (autor_id, tytul, rok) VALUES (?, ?, ?)\");\n        mysqli_stmt_bind_param($stmt, \"isi\", $autorId, $tytul, $rok);\n        if (mysqli_stmt_execute($stmt)) {\n            $komunikat = \"Dodano książkę: \" . $tytul;\n        }\n        mysqli_stmt_close($stmt);\n    }\n}\n\n$szukaj = trim($_GET[\"szukaj\"] ?? \"\");\n?>\n<!DOCTYPE html>\n<html lang=\"pl\">\n<head>\n  <meta charset=\"UTF-8\">\n  <title>Katalog książek — biblioteka</title>\n  <link rel=\"stylesheet\" href=\"styl.css\">\n</head>\n<body>\n  <header>\n    <h1>Katalog książek biblioteki</h1>\n  </header>\n\n  <main>\n    <section class=\"panel\">\n      <h2>Dodaj nową książkę</h2>\n      <form method=\"post\" action=\"index.php\" class=\"form-grid\">\n        <label>\n          Tytuł książki\n          <input type=\"text\" name=\"tytul\" required>\n        </label>\n        <label>\n          Autor\n          <select name=\"autor_id\" required>\n            <?php\n            $resAutorzy = mysqli_query($conn, \"SELECT id, imie, nazwisko FROM autorzy ORDER BY nazwisko ASC\");\n            while ($autor = mysqli_fetch_assoc($resAutorzy)) {\n                $id = (int)$autor[\"id\"];\n                $opis = htmlspecialchars($autor[\"imie\"] . \" \" . $autor[\"nazwisko\"], ENT_QUOTES, \"UTF-8\");\n                echo \"<option value=\\\"{$id}\\\">{$opis}</option>\\n\";\n            }\n            ?>\n          </select>\n        </label>\n        <label>\n          Rok wydania\n          <input type=\"number\" name=\"rok\" min=\"1400\" max=\"2100\" required>\n        </label>\n        <button type=\"submit\">Dodaj książkę</button>\n      </form>\n      <?php if ($komunikat !== \"\"): ?>\n        <p class=\"komunikat\"><?php echo htmlspecialchars($komunikat, ENT_QUOTES, \"UTF-8\"); ?></p>\n      <?php endif; ?>\n    </section>\n\n    <section class=\"panel\">\n      <h2>Lista książek</h2>\n      <form method=\"get\" action=\"index.php\" class=\"form-grid\">\n        <label>\n          Szukaj po tytule\n          <input type=\"text\" name=\"szukaj\" value=\"<?php echo htmlspecialchars($szukaj, ENT_QUOTES, \"UTF-8\"); ?>\">\n        </label>\n        <button type=\"submit\">Filtruj</button>\n      </form>\n\n      <table>\n        <thead>\n          <tr>\n            <th>Tytuł</th>\n            <th>Autor</th>\n            <th>Rok</th>\n          </tr>\n        </thead>\n        <tbody>\n          <?php\n          if ($szukaj !== \"\") {\n              $wzorzec = \"%\" . $szukaj . \"%\";\n              $stmtLista = mysqli_prepare(\n                  $conn,\n                  \"SELECT k.tytul, CONCAT(a.imie, ' ', a.nazwisko) AS autor, k.rok FROM ksiazki k JOIN autorzy a ON a.id = k.autor_id WHERE k.tytul LIKE ? ORDER BY k.rok DESC\"\n              );\n              mysqli_stmt_bind_param($stmtLista, \"s\", $wzorzec);\n              mysqli_stmt_execute($stmtLista);\n              $resKsiazki = mysqli_stmt_get_result($stmtLista);\n          } else {\n              $resKsiazki = mysqli_query(\n                  $conn,\n                  \"SELECT k.tytul, CONCAT(a.imie, ' ', a.nazwisko) AS autor, k.rok FROM ksiazki k JOIN autorzy a ON a.id = k.autor_id ORDER BY k.rok DESC\"\n              );\n          }\n\n          while ($row = mysqli_fetch_assoc($resKsiazki)) {\n              $t = htmlspecialchars((string)$row[\"tytul\"], ENT_QUOTES, \"UTF-8\");\n              $a = htmlspecialchars((string)$row[\"autor\"], ENT_QUOTES, \"UTF-8\");\n              $r = (int)$row[\"rok\"];\n              echo \"<tr><td>{$t}</td><td>{$a}</td><td>{$r}</td></tr>\\n\";\n          }\n\n          mysqli_close($conn);\n          ?>\n        </tbody>\n      </table>\n    </section>\n  </main>\n</body>\n</html>\n"
  },
  {
    "name": "styl.css",
    "content": "* {\n  box-sizing: border-box;\n}\n\nbody {\n  margin: 0;\n  font-family: system-ui, -apple-system, sans-serif;\n  background: #f4f6f9;\n  color: #1e293b;\n  line-height: 1.5;\n}\n\nheader {\n  background: #1d4ed8;\n  color: #fff;\n  padding: 1.25rem 1.5rem;\n}\n\nheader h1 {\n  margin: 0;\n  font-size: 1.5rem;\n}\n\nmain {\n  max-width: 960px;\n  margin: 1.5rem auto;\n  padding: 0 1rem;\n  display: grid;\n  gap: 1.25rem;\n}\n\n.panel {\n  background: #fff;\n  border: 1px solid #e2e8f0;\n  border-radius: 10px;\n  padding: 1rem 1.25rem;\n}\n\n.form-grid {\n  display: grid;\n  gap: 0.75rem;\n  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));\n  align-items: end;\n}\n\nlabel {\n  display: flex;\n  flex-direction: column;\n  gap: 0.25rem;\n  font-size: 0.875rem;\n  font-weight: 600;\n}\n\ninput, select, button {\n  font: inherit;\n  padding: 0.5rem 0.65rem;\n  border-radius: 6px;\n  border: 1px solid #cbd5e1;\n}\n\nbutton {\n  background: #1d4ed8;\n  color: #fff;\n  border-color: #1d4ed8;\n  cursor: pointer;\n  font-weight: 600;\n}\n\nbutton:hover {\n  background: #1e40af;\n}\n\n.komunikat {\n  margin-top: 0.75rem;\n  padding: 0.6rem 0.85rem;\n  border-radius: 6px;\n  background: #dcfce7;\n  color: #166534;\n  font-weight: 500;\n}\n\ntable {\n  width: 100%;\n  border-collapse: collapse;\n  margin-top: 0.75rem;\n}\n\nth, td {\n  border-bottom: 1px solid #e2e8f0;\n  padding: 0.6rem 0.75rem;\n  text-align: left;\n}\n\nth {\n  background: #f8fafc;\n}\n"
  },
  {
    "name": "baza.sql",
    "content": "-- Zrzut bazy danych: biblioteka (MariaDB / INF.03)\nSET SQL_MODE = \"NO_AUTO_VALUE_ON_ZERO\";\nSTART TRANSACTION;\nSET time_zone = \"+00:00\";\n\nCREATE TABLE `autorzy` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `imie` varchar(50) NOT NULL,\n  `nazwisko` varchar(60) NOT NULL,\n  PRIMARY KEY (`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `autorzy` (`id`, `imie`, `nazwisko`) VALUES\n(1, 'Bolesław', 'Prus'),\n(2, 'Adam', 'Mickiewicz'),\n(3, 'Stanisław', 'Lem'),\n(4, 'Olga', 'Tokarczuk');\n\nCREATE TABLE `ksiazki` (\n  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,\n  `autor_id` int(11) UNSIGNED NOT NULL,\n  `tytul` varchar(120) NOT NULL,\n  `rok` int(11) NOT NULL,\n  PRIMARY KEY (`id`),\n  KEY `idx_autor` (`autor_id`),\n  FOREIGN KEY (`autor_id`) REFERENCES `autorzy`(`id`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;\n\nINSERT INTO `ksiazki` (`id`, `autor_id`, `tytul`, `rok`) VALUES\n(1, 1, 'Lalka', 1890),\n(2, 1, 'Faraon', 1897),\n(3, 2, 'Pan Tadeusz', 1834),\n(4, 3, 'Cyberiada', 1965),\n(5, 4, 'Bieguni', 2007);\n\nCOMMIT;\n"
  }
]$ref$::jsonb;
  v_tests jsonb := $tests$[
  {
    "id": "php-connect",
    "name": "Skrypt łączy się z bazą przez mysqli_connect",
    "type": "source_matches",
    "file": "index.php",
    "mode": "regex",
    "value": "mysqli_connect|new\\s+mysqli",
    "points": 1
  },
  {
    "id": "php-close",
    "name": "Skrypt zamyka połączenie z bazą (mysqli_close / ->close)",
    "type": "source_matches",
    "file": "index.php",
    "mode": "regex",
    "value": "mysqli_close|->\\s*close\\s*\\(",
    "points": 1
  },
  {
    "id": "php-autorzy-select",
    "name": "Skrypt 1: lista <option> w select zawiera autorów z bazy",
    "type": "selector_count",
    "page": "index.php",
    "selector": "select[name='autor_id'] option",
    "min": 4,
    "points": 1
  },
  {
    "id": "php-tabela-wiersze",
    "name": "Skrypt 3: tabela wyświetla 5 książek startowych z bazy",
    "type": "selector_count",
    "page": "index.php",
    "selector": "tbody tr",
    "min": 5,
    "points": 1
  },
  {
    "id": "php-get-lista",
    "name": "GET index.php: wyświetla tytuły i autorów (Lalka, Bolesław Prus)",
    "type": "php_request",
    "page": "index.php",
    "method": "GET",
    "schemaFile": "baza.sql",
    "bodyMode": "contains",
    "bodyValue": "Bolesław Prus",
    "ignoreCase": true,
    "points": 1
  },
  {
    "id": "php-get-filtr-ok",
    "name": "GET ?szukaj=Lalka: wyświetla pasującą książkę (Lalka)",
    "type": "php_request",
    "page": "index.php",
    "method": "GET",
    "query": "szukaj=Lalka",
    "schemaFile": "baza.sql",
    "bodyMode": "contains",
    "bodyValue": "Lalka",
    "ignoreCase": true,
    "points": 1
  },
  {
    "id": "php-get-filtr-odrzuca",
    "name": "GET ?szukaj=Lalka: ukrywa niepasujące książki (Pan Tadeusz)",
    "type": "php_request",
    "page": "index.php",
    "method": "GET",
    "query": "szukaj=Lalka",
    "schemaFile": "baza.sql",
    "bodyMode": "not_contains",
    "bodyValue": "Pan Tadeusz",
    "ignoreCase": true,
    "points": 1
  },
  {
    "id": "php-post-dodaj",
    "name": "POST index.php: dopisuje nową książkę do bazy i wyświetla ją na stronie",
    "type": "php_request",
    "page": "index.php",
    "method": "POST",
    "postData": {
      "tytul": "Solaris",
      "autor_id": "3",
      "rok": "1961"
    },
    "schemaFile": "baza.sql",
    "bodyMode": "contains",
    "bodyValue": "Solaris",
    "ignoreCase": false,
    "checkSql": "SELECT COUNT(*) FROM ksiazki WHERE tytul = 'Solaris' AND autor_id = 3 AND rok = 1961",
    "expectedSqlValue": "1",
    "followRedirects": true,
    "points": 1
  }
]$tests$::jsonb;
  v_criteria jsonb := $crit$[
  {
    "id": "php-bezpieczenstwo",
    "name": "Ochrona przed SQL Injection i XSS (zapytania parametryzowane / escape + htmlspecialchars)",
    "description": "Dane z formularza nie trafiają bez zabezpieczenia prosto do zapytania SQL ani HTML.",
    "points": 1
  },
  {
    "id": "php-czystosc",
    "name": "Czytelność kodu PHP i poprawne domykanie znaczników HTML",
    "description": "Kod podzielony na logiczne bloki, bez ostrzeżeń PHP w konsoli.",
    "points": 1
  }
]$crit$::jsonb;
  v_id uuid;
begin
  select id into v_id from practical_tasks where title = v_title limit 1;

  if v_id is null then
    insert into practical_tasks (
      title, summary, content_md, files, reference_files,
      auto_tests, manual_criteria, default_minutes,
      allow_new_files, student_can_run_tests, practice, runtime, is_ready
    ) values (
      v_title, v_summary, v_content, v_files, v_ref,
      v_tests, v_criteria, 60,
      false, true, false, 'php', true
    );
  else
    update practical_tasks set
      summary = v_summary,
      content_md = v_content,
      files = v_files,
      reference_files = v_ref,
      auto_tests = v_tests,
      manual_criteria = v_criteria,
      default_minutes = 60,
      allow_new_files = false,
      student_can_run_tests = true,
      runtime = 'php',
      is_ready = true
    where id = v_id;
  end if;
end $$;
