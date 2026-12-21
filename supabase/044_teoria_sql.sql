-- generuj: sql 044
-- =============================================================================
-- 044_teoria_sql.sql — teoria do podtematów: sql
--
-- Uruchom po 033_subtopic_notes.sql.
--
-- PLIK GENEROWANY: źródła w scripts/teoria/<dział>/*.md, generator
-- scripts/teoria/generuj.mjs. Poprawiasz treść w pliku .md i generujesz od nowa.
-- Istniejących notatek nie nadpisuje (on conflict do nothing).
--
--   sql: sql-agregacja, sql-ddl, sql-dml, sql-erd, sql-import, sql-join, sql-podzapytania, sql-projektowanie, sql-raporty, sql-select, sql-spojnosc, sql-uprawnienia
-- =============================================================================

do $$
begin
  if to_regclass('public.subtopic_notes') is null then
    raise exception 'Brakuje migracji 033_subtopic_notes.sql — uruchom ją przed 044.';
  end if;
end $$;

insert into subtopic_notes (subtopic_id, content_md)
select n.id, n.tresc
from (values
  ($t0$sql-agregacja$t0$, $t0$**W skrócie:** funkcje agregujące zamieniają wiele wierszy w **jedną wartość**: liczbę, sumę, średnią, minimum, maksimum. `GROUP BY` liczy je osobno dla każdej grupy (np. każdej klasy), a `HAVING` filtruje już policzone grupy.

## Pojęcia

| Funkcja | Wynik |
|---|---|
| `COUNT(*)` | liczba wierszy |
| `COUNT(kolumna)` | liczba wierszy, w których kolumna **nie jest** `NULL` |
| `COUNT(DISTINCT kolumna)` | liczba różnych wartości |
| `SUM(kolumna)` | suma |
| `AVG(kolumna)` | średnia (pomija `NULL`) |
| `MIN(kolumna)`, `MAX(kolumna)` | najmniejsza / największa wartość (także daty i teksty) |
| `ROUND(x, 2)` | zaokrąglenie do 2 miejsc — często razem z `AVG` |

## Przykłady

```sql
-- ilu jest uczniów
SELECT COUNT(*) AS liczba FROM uczniowie;

-- średnia ocen w szkole, zaokrąglona
SELECT ROUND(AVG(srednia), 2) AS srednia_szkoly FROM uczniowie;

-- liczba uczniów w każdej klasie
SELECT klasa, COUNT(*) AS liczba
FROM uczniowie
GROUP BY klasa;

-- klasy, które mają więcej niż 25 uczniów
SELECT klasa, COUNT(*) AS liczba
FROM uczniowie
GROUP BY klasa
HAVING COUNT(*) > 25;

-- suma zamówień każdego klienta, od największej, tylko zamówienia z 2026 r.
SELECT k.nazwisko, SUM(z.kwota) AS razem
FROM zamowienia z
JOIN klienci k ON z.klient_id = k.id
WHERE YEAR(z.data) = 2026
GROUP BY k.id, k.nazwisko
ORDER BY razem DESC;
```

## WHERE czy HAVING?

| | `WHERE` | `HAVING` |
|---|---|---|
| kiedy działa | **przed** grupowaniem | **po** grupowaniu |
| co filtruje | pojedyncze wiersze | całe grupy |
| czy może zawierać `COUNT`, `SUM`… | nie | tak |

Kolejność wykonania zapytania: `FROM` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY` → `LIMIT`.

## Na egzaminie

- Każda kolumna w `SELECT`, która **nie jest** w funkcji agregującej, powinna być w `GROUP BY`.
- Warunek na wynik funkcji (`COUNT(*) > 5`, `AVG(cena) < 100`) idzie do `HAVING`, nie do `WHERE`.
- `COUNT(*)` liczy wszystkie wiersze, `COUNT(email)` — tylko te z wpisanym e-mailem.
- Bez `GROUP BY` funkcja agregująca zwraca **jeden** wiersz dla całej tabeli.
- Przydatne funkcje dat: `YEAR(data)`, `MONTH(data)`, `CURDATE()`, `NOW()`.

## Sprawdź się

1. Jak policzyć, ile produktów jest w każdej kategorii?
2. Dlaczego `WHERE COUNT(*) > 3` jest błędem?
3. Tabela ma 10 wierszy, w 3 z nich `telefon` to `NULL`. Ile zwróci `COUNT(telefon)`?

**Odpowiedzi:** 1. `SELECT kategoria, COUNT(*) FROM produkty GROUP BY kategoria;` 2. `WHERE` działa przed grupowaniem, więc nie zna jeszcze wyniku `COUNT` — warunek trzeba przenieść do `HAVING`. 3. 7.$t0$),
  ($t0$sql-ddl$t0$, $t0$**W skrócie:** DDL (*Data Definition Language*) to polecenia, które tworzą i zmieniają **strukturę** bazy: `CREATE` (utwórz), `ALTER` (zmień), `DROP` (usuń). Nie dotyczą pojedynczych wierszy — od tego jest DML.

## Pojęcia

| Polecenie | Działanie |
|---|---|
| `CREATE DATABASE nazwa` | nowa baza danych |
| `CREATE TABLE nazwa (…)` | nowa tabela z kolumnami i ograniczeniami |
| `ALTER TABLE nazwa …` | zmiana istniejącej tabeli: dodanie, usunięcie, zmiana kolumny |
| `DROP TABLE nazwa` | usunięcie tabeli **razem z danymi** |
| `DROP DATABASE nazwa` | usunięcie całej bazy |
| `TRUNCATE TABLE nazwa` | wyczyszczenie tabeli (struktura zostaje), licznik `AUTO_INCREMENT` wraca do 1 |

## Najczęstsze typy danych (MySQL / MariaDB)

| Typ | Zastosowanie |
|---|---|
| `INT`, `TINYINT`, `BIGINT` | liczby całkowite |
| `DECIMAL(8,2)` | kwoty: 8 cyfr, w tym 2 po przecinku — dokładnie |
| `FLOAT`, `DOUBLE` | liczby zmiennoprzecinkowe (przybliżone) |
| `VARCHAR(n)` | tekst do `n` znaków |
| `TEXT` | długi tekst |
| `CHAR(n)` | tekst o stałej długości, np. `CHAR(11)` na PESEL |
| `DATE`, `TIME`, `DATETIME` | data `'2026-11-30'`, czas, data z czasem |
| `BOOLEAN` | w MySQL to `TINYINT(1)`: 0 albo 1 |
| `ENUM('a','b')` | jedna wartość z listy |

## Ograniczenia (constraints)

| Ograniczenie | Znaczenie |
|---|---|
| `PRIMARY KEY` | klucz główny |
| `AUTO_INCREMENT` | kolejny numer nadawany automatycznie |
| `NOT NULL` | wartość wymagana |
| `UNIQUE` | wartości nie mogą się powtarzać |
| `DEFAULT wartość` | wartość domyślna |
| `FOREIGN KEY … REFERENCES …` | klucz obcy |
| `CHECK (warunek)` | warunek na wartość (MySQL 8.0.16+, MariaDB 10.2+) |

```sql
CREATE DATABASE szkola CHARACTER SET utf8mb4 COLLATE utf8mb4_polish_ci;
USE szkola;

CREATE TABLE klasy (
  id    INT AUTO_INCREMENT PRIMARY KEY,
  nazwa VARCHAR(5) NOT NULL UNIQUE
);

CREATE TABLE uczniowie (
  id        INT AUTO_INCREMENT PRIMARY KEY,
  imie      VARCHAR(50) NOT NULL,
  nazwisko  VARCHAR(50) NOT NULL,
  srednia   DECIMAL(3,2) DEFAULT 0 CHECK (srednia BETWEEN 0 AND 6),
  klasa_id  INT,
  FOREIGN KEY (klasa_id) REFERENCES klasy(id) ON DELETE SET NULL
);
```

`ON DELETE CASCADE` — usunięcie klasy usuwa jej uczniów; `ON DELETE SET NULL` — uczniowie zostają z pustym `klasa_id`; domyślnie (`RESTRICT`) baza nie pozwoli usunąć klasy, która ma uczniów.

## ALTER TABLE

```sql
ALTER TABLE uczniowie ADD email VARCHAR(100);              -- nowa kolumna
ALTER TABLE uczniowie ADD COLUMN pesel CHAR(11) AFTER nazwisko;
ALTER TABLE uczniowie MODIFY imie VARCHAR(80) NOT NULL;     -- zmiana typu
ALTER TABLE uczniowie CHANGE email adres_email VARCHAR(100); -- zmiana nazwy i typu
ALTER TABLE uczniowie RENAME COLUMN pesel TO nr_pesel;     -- sama nazwa (MySQL 8)
ALTER TABLE uczniowie DROP COLUMN adres_email;             -- usunięcie kolumny
ALTER TABLE uczniowie ADD UNIQUE (nr_pesel);
RENAME TABLE uczniowie TO uczen;                           -- zmiana nazwy tabeli
```

## Na egzaminie

- `DROP TABLE` usuwa tabelę **i dane**, `TRUNCATE` usuwa wszystkie wiersze, ale tabela zostaje, `DELETE` (DML) usuwa wybrane wiersze.
- Zmiana nazwy kolumny: `CHANGE stara nowa TYP` albo `RENAME COLUMN stara TO nowa`. Zmiana samego typu: `MODIFY`.
- Klucz obcy działa w silniku **InnoDB** (domyślny w MySQL i MariaDB).
- Polskie znaki: kodowanie `utf8mb4`, porównywanie `utf8mb4_polish_ci` (albo `utf8mb4_general_ci`).

## Sprawdź się

1. Jak dodać do tabeli `produkty` kolumnę `cena` typu `DECIMAL(10,2)`?
2. Czym różni się `TRUNCATE TABLE` od `DROP TABLE`?
3. Co zapewnia `AUTO_INCREMENT`?

**Odpowiedzi:** 1. `ALTER TABLE produkty ADD cena DECIMAL(10,2);` 2. `TRUNCATE` usuwa wszystkie wiersze, ale zostawia tabelę; `DROP` usuwa tabelę razem z danymi i strukturą. 3. Automatyczne nadawanie kolejnych liczb przy dopisywaniu wiersza (zwykle w kluczu głównym).$t0$),
  ($t0$sql-dml$t0$, $t0$**W skrócie:** DML (*Data Manipulation Language*) zmienia **dane** w tabelach: `INSERT` dopisuje wiersze, `UPDATE` zmienia istniejące, `DELETE` usuwa. `UPDATE` i `DELETE` bez `WHERE` działają na **całej tabeli** — to najczęstszy i najgroźniejszy błąd.

## Pojęcia

| Polecenie | Działanie |
|---|---|
| `INSERT INTO t (kolumny) VALUES (…)` | dopisanie wiersza |
| `INSERT INTO t (…) VALUES (…), (…), (…)` | kilka wierszy naraz |
| `INSERT INTO t (…) SELECT …` | dopisanie wyniku zapytania |
| `UPDATE t SET kol = wartość WHERE …` | zmiana wartości w wybranych wierszach |
| `DELETE FROM t WHERE …` | usunięcie wybranych wierszy |

## Przykłady

```sql
-- jeden wiersz; id nadaje AUTO_INCREMENT, więc go pomijamy
INSERT INTO uczniowie (imie, nazwisko, klasa, srednia)
VALUES ('Anna', 'Nowak', '2a', 4.75);

-- kilka wierszy jednym poleceniem
INSERT INTO klasy (nazwa) VALUES ('1a'), ('2a'), ('4e');

-- podwyżka o 10% dla wszystkich z działu IT
UPDATE pracownicy
SET pensja = pensja * 1.10
WHERE dzial = 'IT';

-- zmiana kilku kolumn naraz
UPDATE uczniowie
SET klasa = '3a', srednia = 5.00
WHERE id = 7;

-- usunięcie zamówień starszych niż 2020 r.
DELETE FROM zamowienia WHERE data < '2020-01-01';

-- skopiowanie archiwalnych wierszy do innej tabeli
INSERT INTO archiwum (id, nazwa, data)
SELECT id, nazwa, data FROM zamowienia WHERE data < '2020-01-01';
```

## Jak nie zniszczyć danych

1. Najpierw sprawdź warunek zwykłym `SELECT`:
   ```sql
   SELECT * FROM zamowienia WHERE data < '2020-01-01';
   ```
2. Dopiero gdy wynik się zgadza, podmień `SELECT *` na `DELETE`.
3. Przy większych zmianach użyj transakcji — `ROLLBACK` cofa wszystko:
   ```sql
   START TRANSACTION;
   UPDATE konta SET saldo = saldo - 100 WHERE id = 1;
   UPDATE konta SET saldo = saldo + 100 WHERE id = 2;
   COMMIT;   -- albo ROLLBACK;
   ```

## DELETE, TRUNCATE, DROP

| Polecenie | Usuwa | `WHERE` | Licznik `AUTO_INCREMENT` |
|---|---|---|---|
| `DELETE FROM t` | wiersze (wszystkie albo wybrane) | tak | zostaje |
| `TRUNCATE TABLE t` | wszystkie wiersze | nie | wraca do 1 |
| `DROP TABLE t` | tabelę razem z danymi | nie | tabeli już nie ma |

## Na egzaminie

- Liczba i kolejność wartości w `VALUES` musi odpowiadać liście kolumn.
- Teksty i daty w apostrofach, liczby dziesiętne z **kropką**: `4.75`, nie `4,75`.
- `UPDATE` bez `WHERE` zmienia wszystkie wiersze, `DELETE` bez `WHERE` czyści całą tabelę.
- W `UPDATE` przecinkiem oddzielasz kolejne przypisania w `SET`, a nie używasz `AND`.
- Usunięcie wiersza, na który wskazuje klucz obcy, może zostać zablokowane (`RESTRICT`) albo pociągnąć powiązane wiersze (`CASCADE`).

## Sprawdź się

1. Jak dopisać produkt „Mysz” w cenie 49,99 zł do tabeli `produkty(id, nazwa, cena)`, gdzie `id` jest `AUTO_INCREMENT`?
2. Co jest źle w `UPDATE uczniowie SET klasa = '2a' AND srednia = 5 WHERE id = 3;`?
3. Czym różni się `DELETE FROM t` od `TRUNCATE TABLE t`?

**Odpowiedzi:** 1. `INSERT INTO produkty (nazwa, cena) VALUES ('Mysz', 49.99);` 2. Przypisania w `SET` oddziela się przecinkiem: `SET klasa = '2a', srednia = 5`. Z `AND` MySQL policzy wyrażenie logiczne i wpisze do `klasa` wartość 0 lub 1. 3. Oba usuwają wszystkie wiersze, ale `TRUNCATE` jest szybszy, nie przyjmuje `WHERE` i zeruje licznik `AUTO_INCREMENT`.$t0$),
  ($t0$sql-erd$t0$, $t0$**W skrócie:** diagram E/R (*Entity–Relationship*, encja–związek) to rysunek bazy **przed** jej utworzeniem: pokazuje encje, ich atrybuty i związki między nimi wraz z **liczebnością** (1:1, 1:N, N:M). Z gotowego diagramu prawie mechanicznie powstają tabele.

## Pojęcia

| Pojęcie | Znaczenie |
|---|---|
| encja | typ obiektu: `Klient`, `Zamówienie` → przyszła tabela |
| atrybut | cecha encji → kolumna |
| identyfikator | atrybut wyróżniający wystąpienie encji → klucz główny |
| związek | powiązanie encji: klient **składa** zamówienie |
| liczebność (krotność) | ile wystąpień jednej encji łączy się z jednym wystąpieniem drugiej |
| opcjonalność | czy związek jest obowiązkowy (co najmniej 1) czy opcjonalny (0 też wolno) |

## Notacje

| Notacja | Encja | Atrybut | Związek | Liczebność |
|---|---|---|---|---|
| Chena | prostokąt | owal (klucz podkreślony) | romb między encjami | `1`, `N`, `M` przy liniach |
| kurzej stopki (*crow's foot*, Martina) | prostokąt z listą atrybutów | wiersz w prostokącie, klucz `PK`, obcy `FK` | linia | symbole na końcach linii |
| UML (diagram klas) | prostokąt | wiersz w prostokącie | linia | `1`, `0..1`, `1..*`, `0..*` |

Symbole w notacji kurzej stopki (czytamy przy encji, do której linia dochodzi):

| Koniec linii | Znaczenie |
|---|---|
| dwie kreski `‖` | dokładnie jeden |
| kółko i kreska | zero albo jeden |
| kreska i „kurza stopka” | jeden lub więcej |
| kółko i „kurza stopka” | zero lub więcej |

![Symbole kurzej stopki na końcach linii oraz związek klienta z zamówieniem w notacji kurzej stopki i Chena](#wizualizacja-erd-symbole)

## Od diagramu do tabel

```text
[Klient] 1 ──── składa ──── N [Zamówienie] N ──── zawiera ──── M [Produkt]
```

1. Każda encja → tabela: `klienci`, `zamowienia`, `produkty`.
2. Związek **1:N** → klucz obcy po stronie „N”: `zamowienia.klient_id`.
3. Związek **N:M** → tabela pośrednia z dwoma kluczami obcymi i ewentualnymi atrybutami związku (ilość!):

```sql
CREATE TABLE pozycje_zamowienia (
  zamowienie_id INT NOT NULL,
  produkt_id    INT NOT NULL,
  ilosc         INT NOT NULL DEFAULT 1,
  PRIMARY KEY (zamowienie_id, produkt_id),
  FOREIGN KEY (zamowienie_id) REFERENCES zamowienia(id),
  FOREIGN KEY (produkt_id)    REFERENCES produkty(id)
);
```

4. Związek **1:1** → klucz obcy z `UNIQUE` w jednej z tabel (albo połączenie tabel w jedną).

## Na egzaminie

- Liczebność czyta się „z obu stron”: jeden klient składa **wiele** zamówień, jedno zamówienie należy do **jednego** klienta → 1:N.
- W arkuszach diagram bazy jest zwykle narysowany jak w phpMyAdmin (zakładka **Projektant**): tabele z kolumnami, klucz główny oznaczony kluczykiem, linie między kluczem obcym a głównym.
- Związek N:M nie istnieje bezpośrednio w tabelach — zawsze jest tabela pośrednia.
- Narzędzia: phpMyAdmin (Projektant), MySQL Workbench, draw.io, Lucidchart.

## Sprawdź się

1. Lekarz przyjmuje wielu pacjentów, a pacjent może chodzić do wielu lekarzy. Jaki to związek i jak go zapiszesz w tabelach?
2. Co na diagramie Chena oznacza romb?
3. Gdzie trafia klucz obcy przy związku 1:N między `Kategoria` a `Produkt`?

**Odpowiedzi:** 1. N:M — tabela pośrednia, np. `wizyty(lekarz_id, pacjent_id, data)`. 2. Związek między encjami. 3. Do tabeli `produkty` (strona „N”), np. `kategoria_id`.$t0$),
  ($t0$sql-import$t0$, $t0$**W skrócie:** eksport zapisuje bazę (strukturę, dane albo jedno i drugie) do pliku, a import wczytuje taki plik z powrotem. Na egzaminie robi się to zwykle w **phpMyAdmin**: zakładki **Import** i **Eksport**. Najczęstsze formaty to **SQL** (polecenia odtwarzające bazę) i **CSV** (same dane w tekście).

## Pojęcia

| Pojęcie | Znaczenie |
|---|---|
| zrzut (*dump*) | plik `.sql` z poleceniami `CREATE TABLE` i `INSERT`, które odtwarzają bazę |
| CSV | dane jako tekst: wiersz = linia, kolumny oddzielone przecinkiem lub średnikiem |
| sama struktura | tylko `CREATE TABLE` — pusta baza o tym samym układzie |
| same dane | tylko `INSERT` — do tabel, które już istnieją |
| kodowanie | `utf8mb4` — bez tego polskie litery zamieniają się w „krzaczki” |
| `mysqldump` | program z wiersza poleceń do eksportu |

## phpMyAdmin krok po kroku

**Import pliku `.sql` (typowe zadanie na początku egzaminu):**

1. Utwórz pustą bazę o nazwie z arkusza (kodowanie `utf8mb4_polish_ci` lub `utf8mb4_general_ci`).
2. Zaznacz ją po lewej stronie.
3. Zakładka **Import** → *Wybierz plik* → plik `.sql` z arkusza → **Import**.
4. Sprawdź, czy tabele pojawiły się w drzewie i mają dane.

**Eksport:**

- *Szybka* metoda — cała baza w SQL.
- *Niestandardowa* — wybór tabel, „tylko struktura” / „tylko dane” / oba, format (SQL, CSV, JSON, XML…), dopisanie `DROP TABLE IF EXISTS`.

**Import CSV:** zakładka **Import** w wybranej tabeli → format CSV → ustaw separator kolumn (`,` albo `;`), znak otaczający pola (`"`) i zaznacz, czy pierwsza linia zawiera nazwy kolumn.

## Z wiersza poleceń

```bash
# eksport całej bazy do pliku
mysqldump -u root -p szkola > szkola.sql

# tylko struktura, bez danych
mysqldump -u root -p --no-data szkola > szkola_struktura.sql

# import do istniejącej (pustej) bazy
mysql -u root -p szkola < szkola.sql
```

Z poziomu SQL:

```sql
-- wczytanie pliku CSV do tabeli
LOAD DATA INFILE '/tmp/uczniowie.csv'
INTO TABLE uczniowie
FIELDS TERMINATED BY ';' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(imie, nazwisko, klasa);

-- zapis wyniku zapytania do pliku CSV (na serwerze)
SELECT imie, nazwisko FROM uczniowie
INTO OUTFILE '/tmp/lista.csv'
FIELDS TERMINATED BY ';';
```

`LOAD DATA` i `INTO OUTFILE` często blokuje ustawienie `secure_file_priv` — wtedy pozostaje phpMyAdmin albo `mysqldump`.

## Typowe problemy

- **#1046 No database selected** — przed importem nie zaznaczono bazy (a plik nie ma `CREATE DATABASE`/`USE`).
- **#1050 Table already exists** — importujesz drugi raz; usuń tabele albo zaznacz przy eksporcie `DROP TABLE IF EXISTS`.
- **Za duży plik** — limit `upload_max_filesize` w PHP; większe zrzuty wczytuj przez `mysql` z wiersza poleceń.
- **„Krzaczki”** — różne kodowanie pliku i bazy; ustaw `utf8mb4` w obu.
- Przecinek dziesiętny w CSV z polskiego Excela (`4,5`) — baza oczekuje kropki.

## Na egzaminie

- Arkusz prawie zawsze każe zaimportować dostarczony plik `.sql` do bazy o podanej nazwie — bez tego zapytania i skrypt PHP nie zadziałają.
- Kopię bazy (i zrzut ekranu z importu) zapisuje się w folderze z rozwiązaniem, jeśli arkusz tego wymaga.
- Plik `.sql` to zwykły tekst — można go otworzyć w edytorze i sprawdzić nazwy tabel i kolumn.

## Sprawdź się

1. Co zawiera eksport „tylko struktura”?
2. Jak z wiersza poleceń zrobić kopię bazy `sklep` do pliku `sklep.sql`?
3. Co oznacza błąd *No database selected* przy imporcie?

**Odpowiedzi:** 1. Same polecenia `CREATE TABLE` (układ tabel, typy, klucze) bez wierszy z danymi. 2. `mysqldump -u root -p sklep > sklep.sql` 3. Przed importem nie wybrano bazy, do której mają trafić tabele.$t0$),
  ($t0$sql-join$t0$, $t0$**W skrócie:** złączenie (`JOIN`) łączy wiersze z kilku tabel w jeden wynik — zwykle po kluczu obcym, np. uczeń z nazwą swojej klasy. Rodzaj złączenia decyduje, co się dzieje z wierszami, które **nie mają pary**.

## Pojęcia

| Złączenie | Co zwraca |
|---|---|
| `INNER JOIN` (albo samo `JOIN`) | tylko wiersze, które mają parę w obu tabelach |
| `LEFT JOIN` | wszystkie wiersze z **lewej** tabeli; brak pary → kolumny prawej tabeli mają `NULL` |
| `RIGHT JOIN` | wszystkie wiersze z **prawej** tabeli; brak pary → `NULL` po lewej stronie |
| `CROSS JOIN` | iloczyn kartezjański: każdy wiersz z każdym |
| `ON warunek` | warunek łączenia, zwykle `klucz_obcy = klucz_główny` |

MySQL i MariaDB **nie mają** `FULL OUTER JOIN` — zastępuje się go sumą (`UNION`) złączenia lewego i prawego.

![Animacja: wiersze tabel uczniowie i klasy łączone w pary przez INNER, LEFT i RIGHT JOIN, z NULL tam, gdzie brakuje pary](#wizualizacja-sql-join)

## Przykład

Tabele: `klasy(id, nazwa)` i `uczniowie(id, imie, nazwisko, klasa_id)`.

```sql
-- uczniowie z nazwą klasy (pomija uczniów bez klasy)
SELECT u.imie, u.nazwisko, k.nazwa AS klasa
FROM uczniowie u
INNER JOIN klasy k ON u.klasa_id = k.id;

-- wszystkie klasy, także te bez uczniów (wtedy imię i nazwisko to NULL)
SELECT k.nazwa, u.imie, u.nazwisko
FROM klasy k
LEFT JOIN uczniowie u ON u.klasa_id = k.id;

-- klasy, które nie mają żadnego ucznia
SELECT k.nazwa
FROM klasy k
LEFT JOIN uczniowie u ON u.klasa_id = k.id
WHERE u.id IS NULL;
```

Złączenie trzech tabel — dopisujesz kolejne `JOIN`:

```sql
SELECT u.nazwisko, p.nazwa AS przedmiot, o.ocena
FROM oceny o
JOIN uczniowie  u ON o.uczen_id = u.id
JOIN przedmioty p ON o.przedmiot_id = p.id
WHERE p.nazwa = 'Matematyka';
```

## Zapis przez WHERE (stary, ale częsty w arkuszach)

```sql
SELECT uczniowie.nazwisko, klasy.nazwa
FROM uczniowie, klasy
WHERE uczniowie.klasa_id = klasy.id;
```

Działa jak `INNER JOIN`. Bez warunku w `WHERE` dostaniesz iloczyn kartezjański — np. 30 uczniów × 10 klas = 300 wierszy.

## Na egzaminie

- Gdy obie tabele mają kolumnę o tej samej nazwie (`id`, `nazwa`), **musisz** podać tabelę: `klasy.nazwa` albo alias `k.nazwa`. Inaczej błąd *Column 'nazwa' in field list is ambiguous*.
- `JOIN` bez słowa to `INNER JOIN`.
- „Pokaż także te, które nie mają…” → `LEFT JOIN`. „Pokaż tylko te, które nie mają…” → `LEFT JOIN … WHERE prawa.id IS NULL`.
- Warunek łączenia łączy **klucz obcy z kluczem głównym**, nie dwa przypadkowe `id`.

## Sprawdź się

1. Ile wierszy zwróci `INNER JOIN`, jeśli uczeń nie ma przypisanej klasy (`klasa_id` = `NULL`)?
2. Jak wypisać wszystkich autorów, także tych bez książek?
3. Co oznacza błąd *ambiguous column*?

**Odpowiedzi:** 1. Ten uczeń nie pojawi się w wyniku — `INNER JOIN` pomija wiersze bez pary. 2. `SELECT a.nazwisko, k.tytul FROM autorzy a LEFT JOIN ksiazki k ON k.autor_id = a.id;` 3. Nazwa kolumny występuje w kilku złączonych tabelach i trzeba ją poprzedzić nazwą tabeli lub aliasem.$t0$),
  ($t0$sql-podzapytania$t0$, $t0$**W skrócie:** podzapytanie to `SELECT` w nawiasach **wewnątrz** innego zapytania. Najpierw liczy coś pomocniczego (np. średnią cenę), a zapytanie zewnętrzne używa tego wyniku jak zwykłej wartości, listy albo tabeli.

## Pojęcia

| Rodzaj | Gdzie stoi | Co zwraca | Przykład użycia |
|---|---|---|---|
| skalarne | `WHERE`, `SELECT` | jedną wartość | `cena > (SELECT AVG(cena) FROM produkty)` |
| listowe | `WHERE … IN (…)` | jedną kolumnę, wiele wierszy | `id IN (SELECT klient_id FROM zamowienia)` |
| tabelaryczne | `FROM (…) AS alias` | tabelę | wynik pośredni, z którego liczymy dalej |
| skorelowane | `WHERE`, `SELECT` | zależy od wiersza zapytania zewnętrznego | porównanie z średnią **w tej samej** kategorii |

Operatory z podzapytaniami: `IN`, `NOT IN`, `EXISTS`, `NOT EXISTS`, `= ANY`, `> ALL`.

## Przykłady

```sql
-- produkty droższe od średniej
SELECT nazwa, cena
FROM produkty
WHERE cena > (SELECT AVG(cena) FROM produkty);

-- najdroższy produkt (bez LIMIT)
SELECT nazwa, cena
FROM produkty
WHERE cena = (SELECT MAX(cena) FROM produkty);

-- klienci, którzy złożyli choć jedno zamówienie
SELECT imie, nazwisko
FROM klienci
WHERE id IN (SELECT klient_id FROM zamowienia);

-- klienci bez zamówień
SELECT imie, nazwisko
FROM klienci k
WHERE NOT EXISTS (SELECT 1 FROM zamowienia z WHERE z.klient_id = k.id);

-- podzapytanie w FROM: średnia z sum zamówień klientów (alias obowiązkowy)
SELECT AVG(suma) AS srednia_wydatkow
FROM (SELECT klient_id, SUM(kwota) AS suma
      FROM zamowienia
      GROUP BY klient_id) AS t;

-- skorelowane: produkty droższe od średniej w swojej kategorii
SELECT p.nazwa, p.kategoria, p.cena
FROM produkty p
WHERE p.cena > (SELECT AVG(p2.cena) FROM produkty p2 WHERE p2.kategoria = p.kategoria);
```

## Podzapytanie czy JOIN?

Wiele zadań da się rozwiązać na oba sposoby. „Klienci z zamówieniami” to także `SELECT DISTINCT k.* FROM klienci k JOIN zamowienia z ON z.klient_id = k.id`. Podzapytanie jest czytelniejsze, gdy potrzebujesz **wartości pomocniczej** (średnia, maksimum), a `JOIN` — gdy w wyniku mają być **kolumny z obu tabel**.

## Na egzaminie

- Podzapytanie zawsze w **nawiasach**.
- Przy `=`, `>`, `<` podzapytanie musi zwrócić **jedną** wartość — inaczej błąd *Subquery returns more than 1 row*. Dla wielu wartości użyj `IN`.
- Podzapytanie w `FROM` musi mieć alias (`AS t`), inaczej błąd *Every derived table must have its own alias*.
- `NOT IN` z podzapytaniem, które zwraca `NULL`, daje pusty wynik — bezpieczniej użyć `NOT EXISTS`.

## Sprawdź się

1. Jak wybrać uczniów, których średnia jest wyższa niż średnia całej szkoły?
2. Kiedy pojawia się błąd *Subquery returns more than 1 row*?
3. Co jest wymagane, gdy podzapytanie stoi w `FROM`?

**Odpowiedzi:** 1. `SELECT imie, nazwisko FROM uczniowie WHERE srednia > (SELECT AVG(srednia) FROM uczniowie);` 2. Gdy podzapytanie porównywane operatorem `=` (albo `>`, `<`) zwraca więcej niż jeden wiersz. 3. Alias, np. `AS t`.$t0$),
  ($t0$sql-projektowanie$t0$, $t0$**W skrócie:** relacyjna baza danych to zbiór **tabel** powiązanych **kluczami**. Projektowanie polega na wydzieleniu encji (osobnych „rzeczy”), dobraniu im atrybutów, wskazaniu kluczy i relacji, a potem na **normalizacji**, czyli usunięciu powtórzeń danych.

## Pojęcia

| Pojęcie | Znaczenie | Przykład |
|---|---|---|
| encja | obiekt, o którym przechowujemy dane → tabela | `uczniowie`, `klasy` |
| atrybut | cecha encji → kolumna | `imie`, `data_urodzenia` |
| krotka (rekord) | jeden wiersz tabeli | jeden uczeń |
| klucz główny (PK) | kolumna jednoznacznie identyfikująca wiersz; unikalna i nie `NULL` | `id` |
| klucz obcy (FK) | kolumna wskazująca klucz główny innej tabeli | `uczniowie.klasa_id` → `klasy.id` |
| klucz kandydujący | każda kolumna (zestaw kolumn), która mogłaby być kluczem głównym | `pesel`, `email` |
| klucz złożony | klucz z kilku kolumn | `(uczen_id, przedmiot_id)` |
| klucz sztuczny | liczba bez znaczenia, nadawana automatycznie | `id INT AUTO_INCREMENT` |

## Rodzaje relacji

| Relacja | Opis | Jak zapisać w tabelach |
|---|---|---|
| 1:1 | jeden do jednego: osoba – dowód osobisty | klucz obcy z `UNIQUE` w jednej z tabel |
| 1:N | jeden do wielu: klasa – uczniowie | klucz obcy po stronie „wielu” (`uczniowie.klasa_id`) |
| N:M | wiele do wielu: uczniowie – przedmioty | **tabela pośrednia** z dwoma kluczami obcymi |

```sql
-- relacja N:M rozpisana na tabelę pośrednią
CREATE TABLE zapisy (
  uczen_id     INT NOT NULL,
  przedmiot_id INT NOT NULL,
  PRIMARY KEY (uczen_id, przedmiot_id),
  FOREIGN KEY (uczen_id)     REFERENCES uczniowie(id),
  FOREIGN KEY (przedmiot_id) REFERENCES przedmioty(id)
);
```

## Normalizacja

Celem jest to, żeby **każdą informację zapisać w jednym miejscu**. Bez tego pojawiają się **anomalie**: przy dopisywaniu (nie da się dodać klasy bez ucznia), przy modyfikacji (zmiana nazwy wychowawcy w stu wierszach) i przy usuwaniu (skasowanie ostatniego ucznia kasuje informację o klasie).

| Postać | Warunek | Typowy błąd, który usuwa |
|---|---|---|
| 1NF | każda komórka ma **jedną, niepodzielną** wartość; brak powtarzających się grup kolumn | `telefony = "500100200, 600300400"`, kolumny `tel1`, `tel2`, `tel3` |
| 2NF | 1NF + każda kolumna niekluczowa zależy od **całego** klucza (ważne przy kluczu złożonym) | w `zapisy(uczen_id, przedmiot_id, nazwisko_ucznia)` nazwisko zależy tylko od `uczen_id` |
| 3NF | 2NF + kolumny niekluczowe **nie zależą od siebie nawzajem** (brak zależności przechodnich) | `uczniowie(id, klasa_id, wychowawca)` — wychowawca zależy od klasy, nie od ucznia |

Przykład: tabela `zamowienia(id, klient, adres_klienta, produkt, cena)` łamie 3NF — adres zależy od klienta, a cena od produktu. Po normalizacji: `klienci(id, nazwa, adres)`, `produkty(id, nazwa, cena)`, `zamowienia(id, klient_id, produkt_id, data)`.

## Na egzaminie

- Klucz główny: **unikalny i nie `NULL`**. Klucz obcy **może** się powtarzać i może być `NULL`.
- Relację N:M zawsze rozbija się na dwie relacje 1:N przez tabelę pośrednią.
- Pytania o postaci normalne dotyczą zwykle 1NF (wartości atomowe) i 3NF (brak zależności przechodnich).
- Na diagramach z arkusza klucz główny bywa oznaczony kluczykiem albo podkreśleniem, a klucz obcy strzałką do tabeli nadrzędnej.

## Sprawdź się

1. W której tabeli umieścisz klucz obcy przy relacji 1:N między `autorzy` i `ksiazki`?
2. Tabela `osoby` ma kolumnę `jezyki` z wartością `"angielski, niemiecki"`. Którą postać normalną łamie?
3. Czym różni się klucz główny od klucza obcego pod względem unikalności?

**Odpowiedzi:** 1. W `ksiazki` (po stronie „wielu”), np. `autor_id`. 2. Pierwszą (1NF) — wartość nie jest atomowa. 3. Klucz główny musi być unikalny i niepusty; wartości klucza obcego mogą się powtarzać (wiele książek jednego autora).$t0$),
  ($t0$sql-raporty$t0$, $t0$**W skrócie:** w systemie bazodanowym z interfejsem graficznym (MS Access, LibreOffice Base) pracuje się na czterech obiektach: **tabelach** (dane), **kwerendach** (zapisane zapytania), **formularzach** (wygodne wprowadzanie danych) i **raportach** (wydruk i podsumowanie). W MySQL odpowiednikiem zapisanej kwerendy jest **widok** (`VIEW`).

## Pojęcia

| Obiekt | Do czego służy |
|---|---|
| tabela | przechowuje dane |
| kwerenda | pytanie do bazy zapisane pod nazwą; wynik liczy się przy każdym otwarciu |
| formularz | okno do przeglądania i wpisywania danych — pola, listy rozwijane, przyciski |
| raport | sformatowany wynik do wydruku: nagłówki, grupowanie, sumy, numeracja stron |
| widok (`VIEW`) | kwerenda zapisana w bazie SQL, używana jak tabela |

## Rodzaje kwerend (MS Access)

| Kwerenda | Odpowiednik SQL | Działanie |
|---|---|---|
| wybierająca | `SELECT` | pokazuje dane |
| parametryczna | `SELECT … WHERE kol = [Podaj miasto]` | pyta użytkownika o wartość przy uruchomieniu |
| podsumowująca | `SELECT … GROUP BY` z `SUM`, `COUNT` | sumy i liczebności w grupach |
| krzyżowa | brak jednego polecenia | tabela przestawna: wiersze × kolumny z sumą w środku |
| tworząca tabelę | `CREATE TABLE … AS SELECT` | zapisuje wynik w nowej tabeli |
| dołączająca | `INSERT INTO … SELECT` | dopisuje wynik do istniejącej tabeli |
| aktualizująca | `UPDATE` | zmienia dane |
| usuwająca | `DELETE` | usuwa dane |

Kwerendy tworzące, dołączające, aktualizujące i usuwające to **kwerendy funkcjonalne** — zmieniają dane, a nie tylko je pokazują.

## Widok w MySQL — zapisana kwerenda

```sql
CREATE VIEW zamowienia_klientow AS
SELECT k.nazwisko, z.data, z.kwota
FROM zamowienia z
JOIN klienci k ON z.klient_id = k.id;

-- używasz go jak tabeli
SELECT * FROM zamowienia_klientow WHERE kwota > 500 ORDER BY data;

DROP VIEW zamowienia_klientow;
```

Widok nie przechowuje kopii danych — za każdym razem wykonuje zapisane zapytanie. Przydaje się, żeby ukryć skomplikowane złączenie albo dać użytkownikowi dostęp tylko do wybranych kolumn (`GRANT SELECT ON baza.widok …`).

## Formularz i raport w praktyce

- **Formularz** buduje się zwykle kreatorem na podstawie tabeli albo kwerendy. Pole z kluczem obcym warto zamienić na **listę rozwijaną** (pole kombi), żeby użytkownik wybierał nazwę klasy, a nie wpisywał jej numer.
- **Raport** ma sekcje: nagłówek raportu, nagłówek strony, nagłówek grupy, szczegóły, stopka grupy (np. suma w grupie), stopka strony (numer strony), stopka raportu (suma całkowita).
- W aplikacji webowej formularzem jest `form` w HTML, a raportem — tabela z wynikiem zapytania generowana w PHP.

## Na egzaminie

- Kwerenda **parametryczna** pyta o wartość przy uruchomieniu; w Accessie parametr zapisuje się w nawiasach kwadratowych w wierszu *Kryteria*.
- Raport służy do **prezentacji i wydruku**, formularz — do **wprowadzania i edycji** danych.
- `CREATE VIEW nazwa AS SELECT …` — widok to zapisana kwerenda wybierająca.
- Kwerenda krzyżowa ≈ tabela przestawna w arkuszu kalkulacyjnym.

## Sprawdź się

1. Który obiekt bazy wybierzesz do wydrukowania listy uczniów pogrupowanej po klasach z liczbą uczniów w każdej klasie?
2. Jak w MySQL zapisać zapytanie pod nazwą, żeby używać go jak tabeli?
3. Jaka kwerenda w Accessie odpowiada poleceniu `UPDATE`?

**Odpowiedzi:** 1. Raport (z grupowaniem po klasie i sumą w stopce grupy). 2. Utworzyć widok: `CREATE VIEW nazwa AS SELECT …;` 3. Kwerenda aktualizująca.$t0$),
  ($t0$sql-select$t0$, $t0$**W skrócie:** `SELECT` pobiera dane z tabeli. Mówisz **które kolumny** (`SELECT`), **skąd** (`FROM`), **które wiersze** (`WHERE`), **w jakiej kolejności** (`ORDER BY`) i **ile** (`LIMIT`). Kolejność tych klauzul jest stała.

## Pojęcia

| Element | Znaczenie |
|---|---|
| `SELECT *` | wszystkie kolumny |
| `SELECT imie, nazwisko` | wybrane kolumny |
| `AS` | alias — nowa nazwa kolumny w wyniku |
| `DISTINCT` | bez powtórzeń |
| `WHERE warunek` | filtr wierszy |
| `ORDER BY kol ASC / DESC` | sortowanie rosnąco (domyślnie) / malejąco |
| `LIMIT n` | tylko `n` pierwszych wierszy |
| `LIMIT p, n` | pomiń `p` wierszy i pokaż `n` (to samo co `LIMIT n OFFSET p`) |

## Operatory w WHERE

| Operator | Przykład | Znaczenie |
|---|---|---|
| `=`, `<>` (`!=`), `<`, `>`, `<=`, `>=` | `cena > 100` | porównania |
| `AND`, `OR`, `NOT` | `miasto = 'Kraków' AND wiek >= 18` | łączenie warunków |
| `BETWEEN a AND b` | `rok BETWEEN 2000 AND 2010` | zakres **z końcami** |
| `IN (…)` | `klasa IN ('1a', '2a')` | jedna z wartości |
| `LIKE` | `nazwisko LIKE 'Kow%'` | wzorzec: `%` — dowolny ciąg, `_` — jeden znak |
| `IS NULL`, `IS NOT NULL` | `email IS NULL` | brak wartości (**nie** `= NULL`) |

## Przykłady

```sql
-- imię i nazwisko uczniów z klasy 2a, alfabetycznie po nazwisku
SELECT imie, nazwisko
FROM uczniowie
WHERE klasa = '2a'
ORDER BY nazwisko ASC;

-- trzy najdroższe produkty
SELECT nazwa, cena FROM produkty ORDER BY cena DESC LIMIT 3;

-- miasta klientów bez powtórzeń
SELECT DISTINCT miasto FROM klienci;

-- nazwiska zaczynające się na „K” i kończące na „ska”
SELECT nazwisko FROM osoby WHERE nazwisko LIKE 'K%ska';

-- kolumna wyliczana z aliasem
SELECT nazwa, cena * 1.23 AS cena_brutto FROM produkty;

-- sortowanie po dwóch kolumnach: najpierw klasa, w klasie malejąco średnia
SELECT * FROM uczniowie ORDER BY klasa, srednia DESC;
```

Kolejność klauzul, której trzeba pilnować:

```sql
SELECT … FROM … WHERE … GROUP BY … HAVING … ORDER BY … LIMIT …;
```

## Na egzaminie

- Teksty i daty w **apostrofach**: `'2a'`, `'2026-09-01'`. Liczby bez.
- `LIKE 'A%'` — zaczyna się na A; `LIKE '%a'` — kończy się na a; `LIKE '%a%'` — zawiera a; `LIKE '_a%'` — druga litera to a.
- `NULL` porównujesz tylko przez `IS NULL` / `IS NOT NULL`.
- `AND` wiąże mocniej niż `OR` — przy mieszaniu używaj nawiasów: `WHERE (miasto = 'Łódź' OR miasto = 'Radom') AND wiek > 30`.
- Typowe zadanie z arkusza: „wybierz kolumny X i Y, warunek, posortuj malejąco” — napisz je w podanej kolejności kolumn.

## Sprawdź się

1. Jak wybrać produkty o cenie od 10 do 50 zł włącznie?
2. Jak pokazać wiersze od 11. do 20. (paginacja po 10)?
3. Co zwróci `WHERE telefon = NULL`?

**Odpowiedzi:** 1. `SELECT * FROM produkty WHERE cena BETWEEN 10 AND 50;` 2. `… LIMIT 10, 10` (albo `LIMIT 10 OFFSET 10`). 3. Żadnego wiersza — porównanie z `NULL` nigdy nie jest prawdziwe; trzeba napisać `telefon IS NULL`.$t0$),
  ($t0$sql-spojnosc$t0$, $t0$**W skrócie:** spójność (integralność) bazy oznacza, że dane są **poprawne i zgodne ze sobą**: nie ma dwóch takich samych kluczy, zamówień nieistniejących klientów ani wieku równego −5. Pilnują tego ograniczenia w tabelach i transakcje, a gdy coś się zepsuje — narzędzia do sprawdzania i naprawy tabel.

## Rodzaje integralności

| Rodzaj | Co gwarantuje | Czym się ją zapewnia |
|---|---|---|
| encji | każdy wiersz da się jednoznacznie wskazać | `PRIMARY KEY`, `UNIQUE` |
| referencyjna | klucz obcy wskazuje istniejący wiersz | `FOREIGN KEY … REFERENCES` |
| dziedzinowa | wartość ma sens dla kolumny | typ danych, `NOT NULL`, `CHECK`, `ENUM`, `DEFAULT` |
| reguły biznesowe | zasady firmy, np. saldo nie może spaść poniżej zera | `CHECK`, wyzwalacze, logika aplikacji |

```sql
CREATE TABLE zamowienia (
  id        INT AUTO_INCREMENT PRIMARY KEY,
  klient_id INT NOT NULL,
  kwota     DECIMAL(10,2) NOT NULL CHECK (kwota > 0),
  status    ENUM('nowe', 'wyslane', 'zwrot') DEFAULT 'nowe',
  FOREIGN KEY (klient_id) REFERENCES klienci(id) ON DELETE RESTRICT
);
```

## Transakcje i ACID

Transakcja to grupa poleceń wykonywana **w całości albo wcale**:

```sql
START TRANSACTION;
UPDATE konta SET saldo = saldo - 200 WHERE id = 1;
UPDATE konta SET saldo = saldo + 200 WHERE id = 2;
COMMIT;      -- zatwierdź; przy błędzie: ROLLBACK;
```

| Litera | Cecha | Znaczenie |
|---|---|---|
| A | atomowość | wszystko albo nic |
| C | spójność | po transakcji baza spełnia wszystkie reguły |
| I | izolacja | równoległe transakcje sobie nie przeszkadzają |
| D | trwałość | zatwierdzone zmiany przetrwają awarię |

Transakcje obsługuje silnik **InnoDB**; stary MyISAM ich nie ma.

## Diagnostyka — wyszukiwanie złych danych

```sql
-- „sieroty”: zamówienia klientów, których już nie ma
SELECT z.*
FROM zamowienia z
LEFT JOIN klienci k ON z.klient_id = k.id
WHERE k.id IS NULL;

-- duplikaty adresów e-mail
SELECT email, COUNT(*) AS ile
FROM klienci
GROUP BY email
HAVING COUNT(*) > 1;

-- wartości spoza zakresu
SELECT * FROM uczniowie WHERE srednia NOT BETWEEN 1 AND 6;
```

## Sprawdzanie i naprawa tabel

| Polecenie | Działanie |
|---|---|
| `CHECK TABLE t` | sprawdza tabelę pod kątem błędów |
| `REPAIR TABLE t` | naprawia uszkodzoną tabelę (MyISAM, Aria, ARCHIVE, CSV — **nie** InnoDB) |
| `OPTIMIZE TABLE t` | porządkuje plik tabeli po wielu usunięciach |
| `ANALYZE TABLE t` | odświeża statystyki indeksów |
| `mysqlcheck -u root -p --all-databases` | to samo z wiersza poleceń dla wielu baz |

InnoDB naprawia się sam przy starcie serwera (dziennik transakcji). Gdy to nie wystarcza, ratunkiem jest **kopia zapasowa** — dlatego regularny `mysqldump` to część dbania o spójność. W phpMyAdmin te operacje są w zakładce **Operacje** tabeli oraz w liście tabel (*Zaznaczone: Sprawdź / Napraw / Optymalizuj*).

## Na egzaminie

- Klucz obcy = **integralność referencyjna**; klucz główny = **integralność encji**.
- `ROLLBACK` cofa niezatwierdzoną transakcję, `COMMIT` ją zatwierdza.
- ACID: atomowość, spójność, izolacja, trwałość.
- Szukanie wierszy bez pary: `LEFT JOIN … WHERE druga.id IS NULL`. Szukanie powtórzeń: `GROUP BY … HAVING COUNT(*) > 1`.

## Sprawdź się

1. Jakie ograniczenie zapobiega dopisaniu zamówienia dla nieistniejącego klienta?
2. Co się stanie z dwoma poleceniami `UPDATE` w transakcji, jeśli po nich wykonasz `ROLLBACK`?
3. Jak znaleźć powtarzające się numery PESEL w tabeli `osoby`?

**Odpowiedzi:** 1. Klucz obcy (`FOREIGN KEY klient_id REFERENCES klienci(id)`) — integralność referencyjna. 2. Obie zmiany zostaną cofnięte. 3. `SELECT pesel, COUNT(*) FROM osoby GROUP BY pesel HAVING COUNT(*) > 1;`$t0$),
  ($t0$sql-uprawnienia$t0$, $t0$**W skrócie:** serwer bazy danych ma własne konta użytkowników. Konto tworzy się poleceniem `CREATE USER`, prawa nadaje `GRANT`, a odbiera `REVOKE`. Zasada: każdy dostaje **tylko te uprawnienia, których potrzebuje** (zasada najmniejszych uprawnień).

## Pojęcia

| Polecenie | Działanie |
|---|---|
| `CREATE USER 'jan'@'localhost' IDENTIFIED BY 'haslo'` | nowe konto |
| `GRANT prawa ON baza.tabela TO 'jan'@'localhost'` | nadanie uprawnień |
| `REVOKE prawa ON baza.tabela FROM 'jan'@'localhost'` | odebranie uprawnień |
| `SHOW GRANTS FOR 'jan'@'localhost'` | podgląd uprawnień konta |
| `ALTER USER 'jan'@'localhost' IDENTIFIED BY 'nowe'` | zmiana hasła |
| `RENAME USER 'jan'@'localhost' TO 'janek'@'localhost'` | zmiana nazwy konta |
| `DROP USER 'jan'@'localhost'` | usunięcie konta |

Konto to para **nazwa @ host**: `'jan'@'localhost'` łączy się tylko z tego samego komputera, `'jan'@'%'` — z dowolnego, `'jan'@'192.168.1.%'` — z sieci lokalnej.

## Uprawnienia i zakres

| Uprawnienie | Pozwala |
|---|---|
| `SELECT`, `INSERT`, `UPDATE`, `DELETE` | czytać i zmieniać dane |
| `CREATE`, `ALTER`, `DROP`, `INDEX` | zmieniać strukturę |
| `CREATE USER`, `GRANT OPTION` | zarządzać kontami i przekazywać prawa |
| `ALL PRIVILEGES` (`ALL`) | wszystko na danym poziomie |

| Zapis po `ON` | Zakres |
|---|---|
| `*.*` | cały serwer, wszystkie bazy |
| `sklep.*` | wszystkie tabele bazy `sklep` |
| `sklep.produkty` | jedna tabela |
| `SELECT (nazwa, cena) ON sklep.produkty` | wybrane kolumny |

## Przykłady

```sql
-- konto dla aplikacji sklepu: tylko odczyt i dopisywanie w jednej bazie
CREATE USER 'sklep_app'@'localhost' IDENTIFIED BY 'Tr0dne!Haslo';
GRANT SELECT, INSERT ON sklep.* TO 'sklep_app'@'localhost';

-- administrator bazy sklep z prawem przekazywania uprawnień
GRANT ALL PRIVILEGES ON sklep.* TO 'admin_sklep'@'localhost' WITH GRANT OPTION;

-- odebranie prawa do usuwania i zmieniania w tabeli klienci
REVOKE DELETE, UPDATE ON sklep.klienci FROM 'pracownik'@'localhost';

SHOW GRANTS FOR 'sklep_app'@'localhost';
```

**Role** (MySQL 8, MariaDB 10.0.5+) grupują uprawnienia:

```sql
CREATE ROLE 'ksiegowosc';
GRANT SELECT, UPDATE ON firma.faktury TO 'ksiegowosc';
GRANT 'ksiegowosc' TO 'anna'@'localhost';
```

`FLUSH PRIVILEGES` jest potrzebne tylko wtedy, gdy ktoś zmienia tabele uprawnień w bazie `mysql` ręcznie (`INSERT`/`UPDATE`). Po `GRANT`, `REVOKE` i `CREATE USER` zmiany działają od razu.

## Na egzaminie

- `GRANT … TO`, `REVOKE … FROM` — pomylenie `TO` i `FROM` to typowa pułapka w pytaniach.
- `WITH GRANT OPTION` pozwala użytkownikowi nadawać **swoje** uprawnienia innym.
- `root` bez hasła (domyślnie w XAMPP) jest dopuszczalny tylko lokalnie, na komputerze do nauki.
- W phpMyAdmin to samo robi się w zakładce **Konta użytkowników** (*User accounts*).

## Sprawdź się

1. Jak nadać użytkownikowi `'ola'@'localhost'` prawo tylko do odczytu wszystkich tabel bazy `biblioteka`?
2. Co oznacza host `'%'` w nazwie konta?
3. Jak odebrać temu samemu użytkownikowi prawo `SELECT`?

**Odpowiedzi:** 1. `GRANT SELECT ON biblioteka.* TO 'ola'@'localhost';` 2. Połączenie z dowolnego komputera. 3. `REVOKE SELECT ON biblioteka.* FROM 'ola'@'localhost';`$t0$)
) as n(id, tresc)
join subtopics s on s.id = n.id
on conflict (subtopic_id) do nothing;
