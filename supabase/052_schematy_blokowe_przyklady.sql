-- =============================================================================
-- 052_schematy_blokowe_przyklady.sql — dwa rysunki schematów blokowych w teorii
-- podtematu „alg-schematy” (dział algorytmy): rozgałęzienie i pętla.
--
-- Uruchom po 035_teoria_multimedia_algorytmy_cpp_php.sql.
--
-- PLIK GENEROWANY: node scripts/teoria/schematy-przyklady.mjs
-- Treść notatki: scripts/teoria/algorytmy/alg-schematy.md (to samo źródło co w 035).
--
-- Notatka jest podmieniana tylko wtedy, gdy w bazie jest dokładnie jej stara
-- wersja z 035; tekst poprawiony przez nauczyciela zostaje nietknięty.
-- Można uruchamiać wielokrotnie.
-- =============================================================================

update subtopic_notes
set content_md = $t0$**W skrócie:** algorytm można zapisać **słownie (listą kroków)**, **schematem blokowym** (rysunek z ustalonych figur) albo **pseudokodem** (prawie kod, ale bez składni konkretnego języka). Wszystkie trzy opisują to samo — kolejne kroki rozwiązania.

## Bloki schematu

| Blok | Kształt | Znaczenie |
|---|---|---|
| **Start / Stop** | owal | początek i koniec algorytmu |
| **Operacja** | prostokąt | obliczenie, przypisanie, np. `suma ← suma + x` |
| **Wejście / wyjście** | równoległobok | wczytanie danych lub wypisanie wyniku |
| **Decyzja (warunek)** | romb | pytanie z dwiema strzałkami: TAK / NIE |
| Łącznik | małe kółko | połączenie części schematu |

Strzałki pokazują kierunek wykonywania. Z bloku decyzyjnego wychodzą **dwie** strzałki, z pozostałych — jedna.

![Rysunek: owal, prostokąt, równoległobok, romb i małe kółko z podpisami oraz schemat sumy liczb od 1 do n przechodzony krok po kroku](#wizualizacja-schemat-blokowy)

## Struktury sterujące

- **Sekwencja** — kroki jeden po drugim.
- **Rozgałęzienie** — romb z warunkiem, dwie drogi.
- **Pętla (iteracja)** — strzałka wraca do wcześniejszego miejsca, dopóki warunek jest spełniony.

## Ten sam algorytm na trzy sposoby: największa z dwóch liczb

**Lista kroków:**
1. Wczytaj a i b.
2. Jeśli a > b, wynik = a, w przeciwnym razie wynik = b.
3. Wypisz wynik.

**Pseudokod:**

```
wczytaj a, b
jeżeli a > b to
    wynik ← a
w przeciwnym razie
    wynik ← b
wypisz wynik
```

**Schemat blokowy** (przykład 1 — rozgałęzienie):

```text
                        ( START )
                            |
                            v
                     /---------------/
                    /  wczytaj a, b /
                   /---------------/
                            |
                            v
                           / \
                         /     \
             TAK       /         \      NIE
          +----------<   a > b ?   >----------+
          |            \         /            |
          |              \     /              |
          |                \ /                |
          |                                   |
          v                                   v
   +------------+                      +------------+
   | wynik <- a |                      | wynik <- b |
   +------------+                      +------------+
          |                                   |
          +-----------------+-----------------+
                            |
                            v
                     /---------------/
                    /  wypisz wynik /
                   /---------------/
                            |
                            v
                        ( STOP )
```

Czytaj go od START w dół. Z rombu wychodzą dwie drogi: **TAK** (warunek spełniony) i **NIE**; obie schodzą się przed wypisaniem wyniku. Znak `<-` na rysunku to strzałka przypisania `←`.

## Pętla w pseudokodzie: suma liczb od 1 do n

```
wczytaj n
suma ← 0
i ← 1
dopóki i ≤ n wykonuj
    suma ← suma + i
    i ← i + 1
wypisz suma
```

**Schemat blokowy** (przykład 2 — pętla):

```text
                      ( START )
                          |
                          v
                     /------------/
                    /  wczytaj n /
                   /------------/
                          |
                          v
                    +-----------+
                    | suma <- 0 |
                    | i <- 1    |
                    +-----------+
                          |
                          +<------------------------------+
                          |                               |
                          v                               |
                         / \                              |
                       /     \                            |
           NIE       /         \    TAK                   |
          +--------<  i <= n ?   >--------+               |
          |          \         /          |               |
          |            \     /            v               |
          |              \ /    +------------------+      |
          |                     | suma <- suma + i |      |
          |                     | i <- i + 1       |      |
          |                     +------------------+      |
          |                               |               |
          |                               +---------------+
          v
    /--------------/
   /  wypisz suma /
  /--------------/
          |
          v
      ( STOP )
```

Pętlę poznasz po strzałce, która **wraca w górę** — tu z bloku `suma <- suma + i` z powrotem do rombu. Dopóki warunek `i <= n` jest spełniony (TAK), wykonuje się wnętrze pętli; gdy przestaje (NIE), algorytm wychodzi z pętli i wypisuje sumę.

## Na egzaminie

- Romb = decyzja, równoległobok = wejście/wyjście, prostokąt = operacja.
- W pytaniach „co wypisze ten schemat dla danych…” przejdź go ręcznie, zapisując wartości zmiennych w tabelce.
- Strzałka `←` w pseudokodzie oznacza **przypisanie**, nie porównanie.

## Sprawdź się

1. Jakim blokiem oznacza się wczytanie danych?
2. Ile strzałek wychodzi z bloku decyzyjnego?
3. Co wypisze pseudokod z sumą dla n = 4?

**Odpowiedzi:** 1. Równoległobokiem. 2. Dwie (TAK i NIE). 3. 10.$t0$
where subtopic_id = 'alg-schematy'
  and md5(replace(content_md, E'\r\n', E'\n')) = '852c16ef99bb5a4313e31cf01459f227';
