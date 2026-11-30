**W skrócie:** DML (*Data Manipulation Language*) zmienia **dane** w tabelach: `INSERT` dopisuje wiersze, `UPDATE` zmienia istniejące, `DELETE` usuwa. `UPDATE` i `DELETE` bez `WHERE` działają na **całej tabeli** — to najczęstszy i najgroźniejszy błąd.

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

**Odpowiedzi:** 1. `INSERT INTO produkty (nazwa, cena) VALUES ('Mysz', 49.99);` 2. Przypisania w `SET` oddziela się przecinkiem: `SET klasa = '2a', srednia = 5`. Z `AND` MySQL policzy wyrażenie logiczne i wpisze do `klasa` wartość 0 lub 1. 3. Oba usuwają wszystkie wiersze, ale `TRUNCATE` jest szybszy, nie przyjmuje `WHERE` i zeruje licznik `AUTO_INCREMENT`.
