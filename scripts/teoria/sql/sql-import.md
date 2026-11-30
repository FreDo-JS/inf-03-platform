**W skrócie:** eksport zapisuje bazę (strukturę, dane albo jedno i drugie) do pliku, a import wczytuje taki plik z powrotem. Na egzaminie robi się to zwykle w **phpMyAdmin**: zakładki **Import** i **Eksport**. Najczęstsze formaty to **SQL** (polecenia odtwarzające bazę) i **CSV** (same dane w tekście).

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

**Odpowiedzi:** 1. Same polecenia `CREATE TABLE` (układ tabel, typy, klucze) bez wierszy z danymi. 2. `mysqldump -u root -p sklep > sklep.sql` 3. Przed importem nie wybrano bazy, do której mają trafić tabele.
