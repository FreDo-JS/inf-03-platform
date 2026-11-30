**W skrócie:** `SELECT` pobiera dane z tabeli. Mówisz **które kolumny** (`SELECT`), **skąd** (`FROM`), **które wiersze** (`WHERE`), **w jakiej kolejności** (`ORDER BY`) i **ile** (`LIMIT`). Kolejność tych klauzul jest stała.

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

**Odpowiedzi:** 1. `SELECT * FROM produkty WHERE cena BETWEEN 10 AND 50;` 2. `… LIMIT 10, 10` (albo `LIMIT 10 OFFSET 10`). 3. Żadnego wiersza — porównanie z `NULL` nigdy nie jest prawdziwe; trzeba napisać `telefon IS NULL`.
