// Zadanie praktyczne „Katalog książek z formularzem (PHP + MySQL, INF.03)” — źródło migracji 056.
//
// Generowane z .mjs analogicznie do sql-sklep.mjs i react-lista.mjs:
// ten sam plik czyta weryfikacja (uruchamia testy PHP-WASM na bazie i wzorcu).
//
//   node scripts/praktyka/php-biblioteka.mjs    → supabase/056_praktyka_php_zadanie.sql
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, "..", "..");

const BAZA_SQL = `-- Zrzut bazy danych: biblioteka (MariaDB / INF.03)
SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

CREATE TABLE \`autorzy\` (
  \`id\` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  \`imie\` varchar(50) NOT NULL,
  \`nazwisko\` varchar(60) NOT NULL,
  PRIMARY KEY (\`id\`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;

INSERT INTO \`autorzy\` (\`id\`, \`imie\`, \`nazwisko\`) VALUES
(1, 'Bolesław', 'Prus'),
(2, 'Adam', 'Mickiewicz'),
(3, 'Stanisław', 'Lem'),
(4, 'Olga', 'Tokarczuk');

CREATE TABLE \`ksiazki\` (
  \`id\` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  \`autor_id\` int(11) UNSIGNED NOT NULL,
  \`tytul\` varchar(120) NOT NULL,
  \`rok\` int(11) NOT NULL,
  PRIMARY KEY (\`id\`),
  KEY \`idx_autor\` (\`autor_id\`),
  FOREIGN KEY (\`autor_id\`) REFERENCES \`autorzy\`(\`id\`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_polish_ci;

INSERT INTO \`ksiazki\` (\`id\`, \`autor_id\`, \`tytul\`, \`rok\`) VALUES
(1, 1, 'Lalka', 1890),
(2, 1, 'Faraon', 1897),
(3, 2, 'Pan Tadeusz', 1834),
(4, 3, 'Cyberiada', 1965),
(5, 4, 'Bieguni', 2007);

COMMIT;
`;

const STYL_CSS = `* {
  box-sizing: border-box;
}

body {
  margin: 0;
  font-family: system-ui, -apple-system, sans-serif;
  background: #f4f6f9;
  color: #1e293b;
  line-height: 1.5;
}

header {
  background: #1d4ed8;
  color: #fff;
  padding: 1.25rem 1.5rem;
}

header h1 {
  margin: 0;
  font-size: 1.5rem;
}

main {
  max-width: 960px;
  margin: 1.5rem auto;
  padding: 0 1rem;
  display: grid;
  gap: 1.25rem;
}

.panel {
  background: #fff;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 1rem 1.25rem;
}

.form-grid {
  display: grid;
  gap: 0.75rem;
  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
  align-items: end;
}

label {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  font-size: 0.875rem;
  font-weight: 600;
}

input, select, button {
  font: inherit;
  padding: 0.5rem 0.65rem;
  border-radius: 6px;
  border: 1px solid #cbd5e1;
}

button {
  background: #1d4ed8;
  color: #fff;
  border-color: #1d4ed8;
  cursor: pointer;
  font-weight: 600;
}

button:hover {
  background: #1e40af;
}

.komunikat {
  margin-top: 0.75rem;
  padding: 0.6rem 0.85rem;
  border-radius: 6px;
  background: #dcfce7;
  color: #166534;
  font-weight: 500;
}

table {
  width: 100%;
  border-collapse: collapse;
  margin-top: 0.75rem;
}

th, td {
  border-bottom: 1px solid #e2e8f0;
  padding: 0.6rem 0.75rem;
  text-align: left;
}

th {
  background: #f8fafc;
}
`;

const START_INDEX_PHP = `<!DOCTYPE html>
<html lang="pl">
<head>
  <meta charset="UTF-8">
  <title>Katalog książek — biblioteka</title>
  <link rel="stylesheet" href="styl.css">
</head>
<body>
  <header>
    <h1>Katalog książek biblioteki</h1>
  </header>

  <main>
    <section class="panel">
      <h2>Dodaj nową książkę</h2>
      <form method="post" action="index.php" class="form-grid">
        <label>
          Tytuł książki
          <input type="text" name="tytul" required>
        </label>
        <label>
          Autor
          <select name="autor_id" required>
            <!-- Skrypt 1: wstaw opcje <option value="ID">Imię Nazwisko</option> z tabeli autorzy -->
          </select>
        </label>
        <label>
          Rok wydania
          <input type="number" name="rok" min="1400" max="2100" required>
        </label>
        <button type="submit">Dodaj książkę</button>
      </form>
      <!-- Skrypt 2: obsłuż formularz POST (INSERT INTO ksiazki) i wypisz komunikat -->
    </section>

    <section class="panel">
      <h2>Lista książek</h2>
      <form method="get" action="index.php" class="form-grid">
        <label>
          Szukaj po tytule
          <input type="text" name="szukaj" value="<?php echo htmlspecialchars($_GET['szukaj'] ?? '', ENT_QUOTES, 'UTF-8'); ?>">
        </label>
        <button type="submit">Filtruj</button>
      </form>

      <table>
        <thead>
          <tr>
            <th>Tytuł</th>
            <th>Autor</th>
            <th>Rok</th>
          </tr>
        </thead>
        <tbody>
          <!-- Skrypt 3: wypisz wiersze <tr> z tabeli ksiazki połączonej z autorzy (z uwzględnieniem $_GET['szukaj']) -->
        </tbody>
      </table>
    </section>
  </main>
</body>
</html>
`;

const REF_INDEX_PHP = `<?php
$conn = mysqli_connect("localhost", "root", "", "biblioteka");
mysqli_set_charset($conn, "utf8mb4");

$komunikat = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $tytul = trim($_POST["tytul"] ?? "");
    $autorId = (int)($_POST["autor_id"] ?? 0);
    $rok = (int)($_POST["rok"] ?? 0);

    if ($tytul !== "" && $autorId > 0 && $rok >= 1400 && $rok <= 2100) {
        $stmt = mysqli_prepare($conn, "INSERT INTO ksiazki (autor_id, tytul, rok) VALUES (?, ?, ?)");
        mysqli_stmt_bind_param($stmt, "isi", $autorId, $tytul, $rok);
        if (mysqli_stmt_execute($stmt)) {
            $komunikat = "Dodano książkę: " . $tytul;
        }
        mysqli_stmt_close($stmt);
    }
}

$szukaj = trim($_GET["szukaj"] ?? "");
?>
<!DOCTYPE html>
<html lang="pl">
<head>
  <meta charset="UTF-8">
  <title>Katalog książek — biblioteka</title>
  <link rel="stylesheet" href="styl.css">
</head>
<body>
  <header>
    <h1>Katalog książek biblioteki</h1>
  </header>

  <main>
    <section class="panel">
      <h2>Dodaj nową książkę</h2>
      <form method="post" action="index.php" class="form-grid">
        <label>
          Tytuł książki
          <input type="text" name="tytul" required>
        </label>
        <label>
          Autor
          <select name="autor_id" required>
            <?php
            $resAutorzy = mysqli_query($conn, "SELECT id, imie, nazwisko FROM autorzy ORDER BY nazwisko ASC");
            while ($autor = mysqli_fetch_assoc($resAutorzy)) {
                $id = (int)$autor["id"];
                $opis = htmlspecialchars($autor["imie"] . " " . $autor["nazwisko"], ENT_QUOTES, "UTF-8");
                echo "<option value=\\"{$id}\\">{$opis}</option>\\n";
            }
            ?>
          </select>
        </label>
        <label>
          Rok wydania
          <input type="number" name="rok" min="1400" max="2100" required>
        </label>
        <button type="submit">Dodaj książkę</button>
      </form>
      <?php if ($komunikat !== ""): ?>
        <p class="komunikat"><?php echo htmlspecialchars($komunikat, ENT_QUOTES, "UTF-8"); ?></p>
      <?php endif; ?>
    </section>

    <section class="panel">
      <h2>Lista książek</h2>
      <form method="get" action="index.php" class="form-grid">
        <label>
          Szukaj po tytule
          <input type="text" name="szukaj" value="<?php echo htmlspecialchars($szukaj, ENT_QUOTES, "UTF-8"); ?>">
        </label>
        <button type="submit">Filtruj</button>
      </form>

      <table>
        <thead>
          <tr>
            <th>Tytuł</th>
            <th>Autor</th>
            <th>Rok</th>
          </tr>
        </thead>
        <tbody>
          <?php
          if ($szukaj !== "") {
              $wzorzec = "%" . $szukaj . "%";
              $stmtLista = mysqli_prepare(
                  $conn,
                  "SELECT k.tytul, CONCAT(a.imie, ' ', a.nazwisko) AS autor, k.rok FROM ksiazki k JOIN autorzy a ON a.id = k.autor_id WHERE k.tytul LIKE ? ORDER BY k.rok DESC"
              );
              mysqli_stmt_bind_param($stmtLista, "s", $wzorzec);
              mysqli_stmt_execute($stmtLista);
              $resKsiazki = mysqli_stmt_get_result($stmtLista);
          } else {
              $resKsiazki = mysqli_query(
                  $conn,
                  "SELECT k.tytul, CONCAT(a.imie, ' ', a.nazwisko) AS autor, k.rok FROM ksiazki k JOIN autorzy a ON a.id = k.autor_id ORDER BY k.rok DESC"
              );
          }

          while ($row = mysqli_fetch_assoc($resKsiazki)) {
              $t = htmlspecialchars((string)$row["tytul"], ENT_QUOTES, "UTF-8");
              $a = htmlspecialchars((string)$row["autor"], ENT_QUOTES, "UTF-8");
              $r = (int)$row["rok"];
              echo "<tr><td>{$t}</td><td>{$a}</td><td>{$r}</td></tr>\\n";
          }

          mysqli_close($conn);
          ?>
        </tbody>
      </table>
    </section>
  </main>
</body>
</html>
`;

const CONTENT_MD = `## Zadanie: Katalog książek z formularzem (PHP + MySQL, INF.03)

**Czas na wykonanie:** 60 minut.  
**Pliki w projekcie:** \`index.php\` (do uzupełnienia), \`styl.css\` (gotowy), \`baza.sql\` (baza startowa — tylko do podglądu).

Twoim zadaniem jest uzupełnienie strony **\`index.php\`** o trzy skrypty PHP korzystające z rozszerzenia **\`mysqli\`** i bazy danych \`biblioteka\` (tabele \`autorzy\` oraz \`ksiazki\`).

### Wymagania dla skryptów PHP

1. **Połączenie z bazą:** połącz się z bazą danych przez \`mysqli_connect("localhost", "root", "", "biblioteka")\` i na końcu strony zamknij połączenie przez \`mysqli_close(...)\`.
2. **Skrypt 1 — lista autorów w formularzu:**
   - Wewnątrz elementu \`<select name="autor_id">\` wygeneruj elementy \`<option value="ID">Imię Nazwisko</option>\` dla wszystkich autorów z tabeli \`autorzy\` (posortowanych alfabetycznie po nazwisku).
3. **Skrypt 2 — obsługa formularza \`POST\` (dodawanie książki):**
   - Po wysłaniu formularza metodą \`POST\` z polami \`tytul\`, \`autor_id\` i \`rok\` sprawdź, czy dane są poprawne (niepusty tytuł, dodatni \`autor_id\`, rok w przedziale 1400–2100).
   - Dopisz nową książkę do tabeli \`ksiazki\` i wyświetl krótki komunikat potwierdzający (np. zawierający dodany tytuł).
4. **Skrypt 3 — tabela książek i filtrowanie \`GET\`:**
   - Wewnątrz \`<tbody>\` wyświetl wiersze \`<tr><td>tytuł</td><td>imię i nazwisko autora</td><td>rok</td></tr>\` pobierane z połączenia tabel \`ksiazki\` i \`autorzy\`.
   - Jeśli przekazano parametr \`$_GET['szukaj']\`, wyświetl wyłącznie książki, których tytuł zawiera podany fragment tekstu.

### Podpowiedź

- Kliknij **▶ Uruchom PHP** w panelu po prawej, aby uruchomić stronę.
- Możesz na żywo wysyłać formularz dodawania i filtrowania, a następnie przełączyć zakładkę na **Stan bazy**, żeby sprawdzić, czy nowy rekord trafił do tabeli \`ksiazki\`.
`;

const task = {
  title: "Katalog książek z formularzem (PHP + MySQL, INF.03)",
  summary: "Połączenie PHP + mysqli z bazą biblioteka: lista autorów, filtrowanie GET i dodawanie książek formularzem POST.",
  content_md: CONTENT_MD,
  default_minutes: 60,
  runtime: "php",
  allow_new_files: false,
  student_can_run_tests: true,
  practice: false,
  is_ready: true,
  files: [
    { name: "index.php", content: START_INDEX_PHP },
    { name: "styl.css", content: STYL_CSS },
    { name: "baza.sql", content: BAZA_SQL },
  ],
  reference_files: [
    { name: "index.php", content: REF_INDEX_PHP },
    { name: "styl.css", content: STYL_CSS },
    { name: "baza.sql", content: BAZA_SQL },
  ],
  auto_tests: [
    {
      id: "php-connect",
      name: "Skrypt łączy się z bazą przez mysqli_connect",
      type: "source_matches",
      file: "index.php",
      mode: "regex",
      value: "mysqli_connect|new\\s+mysqli",
      points: 1,
    },
    {
      id: "php-close",
      name: "Skrypt zamyka połączenie z bazą (mysqli_close / ->close)",
      type: "source_matches",
      file: "index.php",
      mode: "regex",
      value: "mysqli_close|->\\s*close\\s*\\(",
      points: 1,
    },
    {
      id: "php-autorzy-select",
      name: "Skrypt 1: lista <option> w select zawiera autorów z bazy",
      type: "selector_count",
      page: "index.php",
      selector: "select[name='autor_id'] option",
      min: 4,
      points: 1,
    },
    {
      id: "php-tabela-wiersze",
      name: "Skrypt 3: tabela wyświetla 5 książek startowych z bazy",
      type: "selector_count",
      page: "index.php",
      selector: "tbody tr",
      min: 5,
      points: 1,
    },
    {
      id: "php-get-lista",
      name: "GET index.php: wyświetla tytuły i autorów (Lalka, Bolesław Prus)",
      type: "php_request",
      page: "index.php",
      method: "GET",
      schemaFile: "baza.sql",
      bodyMode: "contains",
      bodyValue: "Bolesław Prus",
      ignoreCase: true,
      points: 1,
    },
    {
      id: "php-get-filtr-ok",
      name: "GET ?szukaj=Lalka: wyświetla pasującą książkę (Lalka)",
      type: "php_request",
      page: "index.php",
      method: "GET",
      query: "szukaj=Lalka",
      schemaFile: "baza.sql",
      bodyMode: "contains",
      bodyValue: "Lalka",
      ignoreCase: true,
      points: 1,
    },
    {
      id: "php-get-filtr-odrzuca",
      name: "GET ?szukaj=Lalka: ukrywa niepasujące książki (Pan Tadeusz)",
      type: "php_request",
      page: "index.php",
      method: "GET",
      query: "szukaj=Lalka",
      schemaFile: "baza.sql",
      bodyMode: "not_contains",
      bodyValue: "Pan Tadeusz",
      ignoreCase: true,
      points: 1,
    },
    {
      id: "php-post-dodaj",
      name: "POST index.php: dopisuje nową książkę do bazy i wyświetla ją na stronie",
      type: "php_request",
      page: "index.php",
      method: "POST",
      postData: {
        tytul: "Solaris",
        autor_id: "3",
        rok: "1961",
      },
      schemaFile: "baza.sql",
      bodyMode: "contains",
      bodyValue: "Solaris",
      ignoreCase: false,
      checkSql: "SELECT COUNT(*) FROM ksiazki WHERE tytul = 'Solaris' AND autor_id = 3 AND rok = 1961",
      expectedSqlValue: "1",
      followRedirects: true,
      points: 1,
    },
  ],
  manual_criteria: [
    {
      id: "php-bezpieczenstwo",
      name: "Ochrona przed SQL Injection i XSS (zapytania parametryzowane / escape + htmlspecialchars)",
      description: "Dane z formularza nie trafiają bez zabezpieczenia prosto do zapytania SQL ani HTML.",
      points: 1,
    },
    {
      id: "php-czystosc",
      name: "Czytelność kodu PHP i poprawne domykanie znaczników HTML",
      description: "Kod podzielony na logiczne bloki, bez ostrzeżeń PHP w konsoli.",
      points: 1,
    },
  ],
};

function dollarTag(text, base) {
  let tag = base;
  while (text.includes(`$${tag}$`)) tag += "_x";
  return tag;
}

function sqlLit(text, base) {
  const tag = dollarTag(text, base);
  return `$${tag}$${text}$${tag}$`;
}

const filesJson = JSON.stringify(task.files, null, 2);
const refJson = JSON.stringify(task.reference_files, null, 2);
const testsJson = JSON.stringify(task.auto_tests, null, 2);
const criteriaJson = JSON.stringify(task.manual_criteria, null, 2);

const sql = `-- =============================================================================
-- 056_praktyka_php_zadanie.sql — wzorcowe zadanie PHP + MySQL (INF.03)
--
-- Wygenerowane przez: node scripts/praktyka/php-biblioteka.mjs
-- Uruchom po 055_praktyka_php.sql.
-- Idempotentne: ponowne uruchomienie aktualizuje definicję bez duplikowania wiersza.
-- =============================================================================

do $$
declare
  v_title text := ${sqlLit(task.title, "title")};
  v_summary text := ${sqlLit(task.summary, "summary")};
  v_content text := ${sqlLit(task.content_md, "md")};
  v_files jsonb := ${sqlLit(filesJson, "files")}::jsonb;
  v_ref jsonb := ${sqlLit(refJson, "ref")}::jsonb;
  v_tests jsonb := ${sqlLit(testsJson, "tests")}::jsonb;
  v_criteria jsonb := ${sqlLit(criteriaJson, "crit")}::jsonb;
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
      v_tests, v_criteria, ${task.default_minutes},
      ${task.allow_new_files}, ${task.student_can_run_tests}, ${task.practice}, '${task.runtime}', ${task.is_ready}
    );
  else
    update practical_tasks set
      summary = v_summary,
      content_md = v_content,
      files = v_files,
      reference_files = v_ref,
      auto_tests = v_tests,
      manual_criteria = v_criteria,
      default_minutes = ${task.default_minutes},
      allow_new_files = ${task.allow_new_files},
      student_can_run_tests = ${task.student_can_run_tests},
      runtime = '${task.runtime}',
      is_ready = ${task.is_ready}
    where id = v_id;
  end if;
end $$;
`;

const outPath = join(root, "supabase", "056_praktyka_php_zadanie.sql");
mkdirSync(dirname(outPath), { recursive: true });
writeFileSync(outPath, sql, "utf8");
console.log(`Zapisano ${outPath} (${task.auto_tests.length} testów, ${task.manual_criteria.length} kryteria)`);
