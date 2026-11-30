**W skrócie:** funkcje agregujące zamieniają wiele wierszy w **jedną wartość**: liczbę, sumę, średnią, minimum, maksimum. `GROUP BY` liczy je osobno dla każdej grupy (np. każdej klasy), a `HAVING` filtruje już policzone grupy.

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

**Odpowiedzi:** 1. `SELECT kategoria, COUNT(*) FROM produkty GROUP BY kategoria;` 2. `WHERE` działa przed grupowaniem, więc nie zna jeszcze wyniku `COUNT` — warunek trzeba przenieść do `HAVING`. 3. 7.
