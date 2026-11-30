**W skrócie:** podzapytanie to `SELECT` w nawiasach **wewnątrz** innego zapytania. Najpierw liczy coś pomocniczego (np. średnią cenę), a zapytanie zewnętrzne używa tego wyniku jak zwykłej wartości, listy albo tabeli.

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

**Odpowiedzi:** 1. `SELECT imie, nazwisko FROM uczniowie WHERE srednia > (SELECT AVG(srednia) FROM uczniowie);` 2. Gdy podzapytanie porównywane operatorem `=` (albo `>`, `<`) zwraca więcej niż jeden wiersz. 3. Alias, np. `AS t`.
