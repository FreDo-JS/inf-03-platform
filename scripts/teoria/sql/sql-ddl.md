**W skrócie:** DDL (*Data Definition Language*) to polecenia, które tworzą i zmieniają **strukturę** bazy: `CREATE` (utwórz), `ALTER` (zmień), `DROP` (usuń). Nie dotyczą pojedynczych wierszy — od tego jest DML.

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

**Odpowiedzi:** 1. `ALTER TABLE produkty ADD cena DECIMAL(10,2);` 2. `TRUNCATE` usuwa wszystkie wiersze, ale zostawia tabelę; `DROP` usuwa tabelę razem z danymi i strukturą. 3. Automatyczne nadawanie kolejnych liczb przy dopisywaniu wiersza (zwykle w kluczu głównym).
