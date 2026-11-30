**W skrócie:** relacyjna baza danych to zbiór **tabel** powiązanych **kluczami**. Projektowanie polega na wydzieleniu encji (osobnych „rzeczy”), dobraniu im atrybutów, wskazaniu kluczy i relacji, a potem na **normalizacji**, czyli usunięciu powtórzeń danych.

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

**Odpowiedzi:** 1. W `ksiazki` (po stronie „wielu”), np. `autor_id`. 2. Pierwszą (1NF) — wartość nie jest atomowa. 3. Klucz główny musi być unikalny i niepusty; wartości klucza obcego mogą się powtarzać (wiele książek jednego autora).
