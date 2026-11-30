**W skrócie:** w systemie bazodanowym z interfejsem graficznym (MS Access, LibreOffice Base) pracuje się na czterech obiektach: **tabelach** (dane), **kwerendach** (zapisane zapytania), **formularzach** (wygodne wprowadzanie danych) i **raportach** (wydruk i podsumowanie). W MySQL odpowiednikiem zapisanej kwerendy jest **widok** (`VIEW`).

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

**Odpowiedzi:** 1. Raport (z grupowaniem po klasie i sumą w stopce grupy). 2. Utworzyć widok: `CREATE VIEW nazwa AS SELECT …;` 3. Kwerenda aktualizująca.
