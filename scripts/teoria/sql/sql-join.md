**W skrócie:** złączenie (`JOIN`) łączy wiersze z kilku tabel w jeden wynik — zwykle po kluczu obcym, np. uczeń z nazwą swojej klasy. Rodzaj złączenia decyduje, co się dzieje z wierszami, które **nie mają pary**.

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

**Odpowiedzi:** 1. Ten uczeń nie pojawi się w wyniku — `INNER JOIN` pomija wiersze bez pary. 2. `SELECT a.nazwisko, k.tytul FROM autorzy a LEFT JOIN ksiazki k ON k.autor_id = a.id;` 3. Nazwa kolumny występuje w kilku złączonych tabelach i trzeba ją poprzedzić nazwą tabeli lub aliasem.
