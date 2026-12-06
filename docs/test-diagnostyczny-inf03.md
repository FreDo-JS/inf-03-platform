# Test diagnostyczny INF.03 — pytania z odpowiedziami

60 pytań opartych na teorii podpiętej do podtematów INF.03. Przy każdym pytaniu: dział, podtemat (z którego pliku teorii pochodzi), typ, poprawna odpowiedź ✅ i wyjaśnienie — uczeń widzi je po oddaniu testu.

> Plik generowany z `scripts/testy/diagnostyczny-inf03.mjs` — poprawki wprowadzaj tam i uruchom skrypt ponownie.
> W tym podglądzie poprawna odpowiedź stoi na pozycji A. W teście (`supabase/049_test_diagnostyczny_inf03.sql`) kolejność opcji jest wylosowana, a poprawne rozkładają się równo między A–D.
> Błędne odpowiedzi są celowo bliskie poprawnej (typowe pomyłki, sąsiednie pojęcia), ale tylko jedna odpowiedź jest prawdziwa.

## Rozkład

| Dział | Pytań |
|---|---|
| Przygotowanie do zawodu programisty | 5 |
| HTML i CSS | 6 |
| Multimedia i projekt strony | 5 |
| Grafika komputerowa (GIMP) | 4 |
| CMS | 4 |
| Algorytmy i programowanie strukturalne | 4 |
| JavaScript | 4 |
| Podstawy C++ | 4 |
| Bazy danych i SQL | 10 |
| PHP | 10 |
| Bezpieczeństwo aplikacji | 4 |

| Typ pytania | Pytań |
|---|---|
| ABCD (jedna odpowiedź) | 25 |
| krótka odpowiedź | 3 |
| przeciąganie par (drag & drop) | 9 |
| checkboxy (kilka odpowiedzi) | 7 |
| uzupełnianie kodu | 16 |

Działy INF.03 **bez notatek z teorią** (na razie tylko linki): BHP, Administracja serwerem WWW, Dokumentacja i wdrożenie, Język angielski zawodowy — nie mają pytań w tej wersji.

## Przygotowanie do zawodu programisty (5)

### 1. Ile wynosi liczba 2F₁₆ zapisana w systemie dziesiętnym?

*ABCD (jedna odpowiedź) · podtemat `pod-liczby`*

- **A.** ✅ 47
- **B.** 45
- **C.** 37
- **D.** 57

> 2·16 + F·1 = 32 + 15 = 47. Pułapki: F to 15 (nie 13), a pierwsza cyfra waży 16, nie 10.

### 2. Podaj wynik iloczynu logicznego (AND) liczb binarnych 1011 i 0110. Zapisz 4 bity.

*krótka odpowiedź · podtemat `pod-binarne`*

✅ Akceptowane: `0010`

> AND daje 1 tylko tam, gdzie oba bity są 1: 1011 AND 0110 = 0010 (OR dałby 1111, XOR — 1101).

### 3. Przeciągnij numer portu do protokołu, który go domyślnie używa.

*przeciąganie par (drag & drop) · podtemat `pod-sieci`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| HTTP | 80 |
| HTTPS | 443 |
| DNS | 53 |
| SSH | 22 |
| FTP | 21 |
| SMTP | 25 |

> Porty dobrze znane: FTP 21, SSH 22, SMTP 25, DNS 53, HTTP 80, HTTPS 443.

### 4. Ile adresów można przydzielić hostom w podsieci z maską /26 (255.255.255.192)?

*ABCD (jedna odpowiedź) · podtemat `pod-adresacja`*

- **A.** ✅ 62
- **B.** 64
- **C.** 63
- **D.** 30

> Na hosty zostaje 32 − 26 = 6 bitów: 2⁶ = 64 adresy, minus adres sieci i adres rozgłoszeniowy = 62.

### 5. Które z poniższych informacji są danymi osobowymi w rozumieniu RODO?

*checkboxy (kilka odpowiedzi) · podtemat `pod-dane-osobowe`*

- ✅ numer PESEL ucznia
- ✅ służbowy adres e-mail jan.kowalski@szkola.pl
- ✅ nagranie głosu, po którym da się rozpoznać osobę
- ⬜ NIP i adres siedziby spółki z o.o.
- ⬜ statystyka: 52% uczniów szkoły dojeżdża autobusem

> Dane osobowe dotyczą osoby fizycznej, którą da się zidentyfikować — także służbowy e-mail z imieniem i nazwiskiem. Dane spółki (osoby prawnej) i zbiorcze statystyki nimi nie są.

## HTML i CSS (6)

### 6. Dopasuj znacznik semantyczny HTML5 do fragmentu strony, który powinien otaczać.

*przeciąganie par (drag & drop) · podtemat `html-struktura`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| header | nagłówek strony z logo i tytułem |
| nav | główne menu z odnośnikami |
| main | główna treść strony — jedna na stronie |
| article | samodzielny wpis na blogu z komentarzami |
| aside | panel boczny z reklamą |
| footer | stopka z danymi autora strony |

> Znaczniki semantyczne opisują rolę fragmentu: header — nagłówek, nav — nawigacja, main — główna treść, article — samodzielna całość, aside — treść poboczna, footer — stopka.

### 7. Jaki kolor będzie miał tekst akapitu, jeśli wszystkie poniższe reguły są w tym samym arkuszu?

*ABCD (jedna odpowiedź) · podtemat `css-selektory`*

```
<p id="info" class="tekst">Uwaga!</p>

p.tekst { color: orange; }
#info   { color: green; }
.tekst  { color: blue; }
p       { color: red; }
```

- **A.** ✅ zielony
- **B.** pomarańczowy
- **C.** niebieski
- **D.** czerwony

> Wygrywa reguła o największej specyficzności, a nie ta zapisana najniżej: identyfikator (#info) jest silniejszy niż znacznik z klasą (p.tekst), sama klasa i sam znacznik.

### 8. Ile pikseli wynosi szerokość elementu liczona od lewej do prawej krawędzi ramki (bez box-sizing)?

*ABCD (jedna odpowiedź) · podtemat `css-selektory`*

```
div {
    width: 300px;
    padding: 20px;
    border: 5px solid black;
    margin: 10px;
}
```

- **A.** ✅ 350 px
- **B.** 370 px
- **C.** 340 px
- **D.** 325 px

> Model pudełkowy: treść 300 + padding 2·20 + ramka 2·5 = 350 px. Margines (wtedy 370) leży poza ramką, a 340 i 325 to policzenie paddingu lub ramki tylko raz albo wcale.

### 9. Blok z aktualnościami ma stałą wysokość 300 px. Uzupełnij regułę tak, aby przy zbyt długiej treści pojawiał się pasek przewijania — ale tylko wtedy, gdy jest potrzebny.

*uzupełnianie kodu · podtemat `css-uklad`*

```
#aktualnosci {
    height: 300px;
    [[1]]: [[2]];
}
```

- luka [[1]]: ✅ `overflow` lub `overflow-y`
- luka [[2]]: ✅ `auto`

> overflow: auto pokazuje pasek tylko przy nadmiarze treści. scroll pokazuje go zawsze, hidden ucina treść, a visible (domyślne) pozwala jej wyjść poza blok.

### 10. Uzupełnij kod tak, aby słowa „do piątku” zostały pogrubione semantycznie — jako tekst ważny, a nie tylko wizualnie.

*uzupełnianie kodu · podtemat `html-struktura`*

```
<p>Prace oddajemy [[1]]do piątku[[2]].</p>
```

- luka [[1]]: ✅ `<strong>`
- luka [[2]]: ✅ `</strong>`

> strong oznacza ważny tekst (przeglądarka go pogrubia, czytnik ekranu akcentuje). Znacznik b tylko pogrubia — bez znaczenia, a em to akcent wyświetlany kursywą.

### 11. Panele w bloku .kontener mają stać obok siebie, a na ekranach o szerokości do 600 px — jeden pod drugim. Uzupełnij kod.

*uzupełnianie kodu · podtemat `css-rwd`*

```
.kontener {
    display: [[1]];
}

@media ([[2]]: 600px) {
    .kontener {
        flex-direction: [[3]];
    }
}
```

- luka [[1]]: ✅ `flex`
- luka [[2]]: ✅ `max-width`
- luka [[3]]: ✅ `column`

> display: flex ustawia dzieci w rzędzie, warunek max-width: 600px działa dla okien do 600 px, a flex-direction: column układa elementy w kolumnie (jeden pod drugim).

## Multimedia i projekt strony (5)

### 12. Uzupełnij kod tak, aby film miał przyciski sterowania, a przeglądarka znała typ pliku.

*uzupełnianie kodu · podtemat `mm-osadzanie`*

```
<video [[1]] width="640">
  <source src="film.mp4" type="[[2]]">
  Twoja przeglądarka nie obsługuje wideo.
</video>
```

- luka [[1]]: ✅ `controls`
- luka [[2]]: ✅ `video/mp4`

> Atrybut controls pokazuje sterowanie odtwarzaczem; type to typ MIME pliku: video/mp4.

### 13. Który z formatów zapisu dźwięku stosuje kompresję stratną?

*ABCD (jedna odpowiedź) · podtemat `mm-formaty`*

- **A.** ✅ MP3
- **B.** FLAC
- **C.** WAV
- **D.** ALAC

> MP3 usuwa część informacji (stratnie). FLAC i ALAC to kompresja bezstratna, a WAV to zwykle dźwięk nieskompresowany.

### 14. Film w tle strony ma startować sam, bez kliknięcia. Które atrybuty elementu video są do tego potrzebne, żeby przeglądarka nie zablokowała odtwarzania?

*checkboxy (kilka odpowiedzi) · podtemat `mm-osadzanie`*

- ✅ autoplay
- ✅ muted
- ⬜ controls
- ⬜ preload="auto"
- ⬜ poster

> Przeglądarki pozwalają na autoodtwarzanie tylko wyciszonego filmu: autoplay + muted. preload mówi tylko, ile danych pobrać z wyprzedzeniem, poster to obrazek przed startem.

### 15. Jaki minimalny współczynnik kontrastu tekstu do tła wymaga WCAG (poziom AA) dla zwykłego tekstu?

*ABCD (jedna odpowiedź) · podtemat `mm-barwy`*

- **A.** ✅ 4,5 : 1
- **B.** 3 : 1
- **C.** 7 : 1
- **D.** 4 : 1

> WCAG AA: 4,5:1 dla zwykłego tekstu, 3:1 tylko dla dużego. 7:1 to poziom AAA.

### 16. Dopasuj element CSS do jego roli w animacji.

*przeciąganie par (drag & drop) · podtemat `mm-animacje`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| @keyframes | definiuje kolejne stany animacji |
| animation-duration | czas trwania jednego cyklu |
| animation-delay | czas oczekiwania przed startem animacji |
| animation-iteration-count | liczba powtórzeń animacji |
| transition | płynne przejście przy zmianie wartości właściwości |

> @keyframes opisuje klatki, animation-duration — długość cyklu, animation-delay — opóźnienie startu, iteration-count — powtórzenia; transition animuje zmianę wartości (np. przy :hover).

## Grafika komputerowa (GIMP) (4)

### 17. Zdjęcie ma wymiary 3000 × 2000 pikseli. Jaki będzie rozmiar wydruku w rozdzielczości 300 DPI?

*ABCD (jedna odpowiedź) · podtemat `gfx-rozdzielczosc`*

- **A.** ✅ 10 × 6,67 cala
- **B.** 10 × 6,67 cm
- **C.** 12,5 × 8,33 cala
- **D.** 25,4 × 16,93 cala

> DPI to punkty na CAL: 3000/300 = 10 cali, 2000/300 ≈ 6,67 cala (to ok. 25,4 × 16,9 cm). 12,5 × 8,33 cala wyszłoby przy 240 DPI.

### 18. Dopasuj format pliku graficznego do jego najważniejszej cechy.

*przeciąganie par (drag & drop) · podtemat `gfx-formaty`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| JPG | kompresja stratna, bez przezroczystości |
| PNG | kompresja bezstratna i pełny kanał alfa |
| GIF | animacja i paleta najwyżej 256 kolorów |
| SVG | opis wektorowy zapisany w XML |

> JPG — zdjęcia (stratnie), PNG — bezstratnie z kanałem alfa, GIF — animacje z paletą 256 barw, SVG — grafika wektorowa (tekst XML).

### 19. Które cechy dotyczą grafiki wektorowej?

*checkboxy (kilka odpowiedzi) · podtemat `gfx-raster-wektor`*

- ✅ można ją powiększać bez utraty jakości
- ✅ obraz jest opisany obiektami: liniami, krzywymi, figurami
- ✅ dla prostego logo plik jest zwykle mniejszy niż bitmapa
- ⬜ jakość zależy od rozdzielczości, w jakiej zapisano plik
- ⬜ przy dużym powiększeniu widać schodkowanie krawędzi

> Wektor = opis matematyczny obiektów, rysowany od nowa w każdej skali. Zależność od rozdzielczości i „schodki” (pikseloza) to cechy grafiki rastrowej.

### 20. W GIMP-ie zamalowujesz fragment maski warstwy na czarno. Co stanie się z tym fragmentem warstwy?

*ABCD (jedna odpowiedź) · podtemat `gfx-zaznaczenia`*

- **A.** ✅ zostanie ukryty, ale jego piksele pozostaną nienaruszone
- **B.** zostanie trwale usunięty z warstwy
- **C.** stanie się półprzezroczysty (krycie 50%)
- **D.** zostanie zamalowany na czarno na samej warstwie

> Na masce czarny ukrywa, biały odsłania, a szarości dają częściową przezroczystość. Maska nie niszczy pikseli — zamalowanie jej na biało przywróci fragment.

## CMS (4)

### 21. W którym pliku WordPress przechowuje dane połączenia z bazą danych (nazwa bazy, użytkownik, hasło)?

*ABCD (jedna odpowiedź) · podtemat `cms-instalacja`*

- **A.** ✅ wp-config.php
- **B.** wp-settings.php
- **C.** wp-load.php
- **D.** configuration.php

> WordPress: wp-config.php. wp-settings.php i wp-load.php to pliki rdzenia ładujące WordPressa, a configuration.php to odpowiednik w Joomli.

### 22. Dopasuj rolę użytkownika WordPressa do jej uprawnień.

*przeciąganie par (drag & drop) · podtemat `cms-tresci`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| Administrator | zarządza całą witryną, wtyczkami i użytkownikami |
| Redaktor | publikuje i edytuje także wpisy innych osób |
| Autor | publikuje i edytuje tylko własne wpisy |
| Współpracownik | pisze wpisy, ale nie może ich opublikować |
| Subskrybent | może tylko zarządzać swoim profilem |

> Role WordPressa mają rosnące uprawnienia: Subskrybent → Współpracownik → Autor → Redaktor → Administrator.

### 23. Co należy zrobić PRZED aktualizacją WordPressa i wtyczek na działającej stronie?

*checkboxy (kilka odpowiedzi) · podtemat `cms-aktualizacje`*

- ✅ kopię zapasową plików strony (motywy, wtyczki, media)
- ✅ kopię zapasową bazy danych
- ⬜ usunąć wp-config.php, żeby aktualizacja utworzyła go od nowa
- ⬜ wyłączyć certyfikat SSL na czas aktualizacji

> Pełna kopia to pliki i baza — dopiero wtedy da się cofnąć nieudaną aktualizację. Usunięcie wp-config.php zerwałoby połączenie z bazą, a SSL nie ma związku z aktualizacją.

### 24. Treść „O nas” ma być stale dostępna w menu, bez daty publikacji i kategorii. Jak ją dodać w WordPressie?

*ABCD (jedna odpowiedź) · podtemat `cms-tresci`*

- **A.** ✅ jako stronę
- **B.** jako wpis
- **C.** jako wpis przypięty na górze bloga
- **D.** jako stronę archiwum kategorii

> Strony są statyczne i hierarchiczne. Wpisy — także przypięte — mają datę, kategorie i tagi, a archiwum kategorii to lista wpisów.

## Algorytmy i programowanie strukturalne (4)

### 25. Uzupełnij funkcję liczącą NWD algorytmem Euklidesa (wersja z resztą z dzielenia).

*uzupełnianie kodu · podtemat `alg-liczbowe`*

```
int nwd(int a, int b) {
    while (b != [[1]]) {
        int r = a [[2]] b;
        a = b;
        b = [[3]];
    }
    return a;
}
```

- luka [[1]]: ✅ `0`
- luka [[2]]: ✅ `%`
- luka [[3]]: ✅ `r`

> Dopóki b ≠ 0: r = a mod b, potem a ← b, b ← r. Wynikiem jest a.

### 26. Tablica ma postać [5, 1, 4, 2]. Jak wygląda po PIERWSZYM przebiegu sortowania bąbelkowego rosnąco? Wpisz liczby oddzielone przecinkami.

*krótka odpowiedź · podtemat `alg-sortowanie`*

✅ Akceptowane: `1, 4, 2, 5`, `1,4,2,5`, `[1, 4, 2, 5]`, `1 4 2 5`

> Porównujemy sąsiadów: (5,1)→zamiana, (5,4)→zamiana, (5,2)→zamiana. Największy element „wypływa” na koniec: 1, 4, 2, 5.

### 27. Dopasuj kształt bloku w schemacie blokowym do jego znaczenia.

*przeciąganie par (drag & drop) · podtemat `alg-schematy`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| owal | początek lub koniec algorytmu |
| prostokąt | operacja (np. przypisanie, obliczenie) |
| romb | warunek — decyzja tak/nie |
| równoległobok | wprowadzenie lub wyprowadzenie danych |

> Standardowe symbole schematów blokowych: owal (start/stop), prostokąt (operacja), romb (warunek), równoległobok (we/wy).

### 28. Sprawdzając, czy liczba n jest pierwsza, do jakiej NAJMNIEJSZEJ wartości wystarczy szukać jej dzielników, żeby wynik był zawsze poprawny?

*ABCD (jedna odpowiedź) · podtemat `alg-liczbowe`*

- **A.** ✅ √n
- **B.** n / 2
- **C.** n − 1
- **D.** log₂ n

> Gdyby n = a·b i oba dzielniki były większe od √n, iloczyn przekroczyłby n — więc wystarczy √n. Granice n/2 i n−1 też dają dobry wynik, ale nie są najmniejsze; log₂ n jest za mała (np. dla 25).

## JavaScript (4)

### 29. Co wypisze ten fragment skryptu w konsoli?

*ABCD (jedna odpowiedź) · podtemat `js-podstawy`*

```
console.log(5 == "5", 5 === "5");
```

- **A.** ✅ true false
- **B.** true true
- **C.** false false
- **D.** false true

> == porównuje po zamianie typów (napis "5" staje się liczbą 5), a === wymaga zgodności wartości i typu — liczba to nie napis.

### 30. Co wypisze skrypt operujący na tablicy?

*ABCD (jedna odpowiedź) · podtemat `js-tablice-obiekty`*

```
const oceny = [4, 5, 3];
oceny.push(6);
console.log(oceny.length, oceny[1]);
```

- **A.** ✅ 4 5
- **B.** 4 4
- **C.** 3 5
- **D.** 4 6

> push dopisuje 6 na końcu, więc tablica ma 4 elementy. Indeksy liczy się od 0: oceny[1] to drugi element, czyli 5.

### 31. Uzupełnij skrypt: pobierz do zmiennej pole o id „imie”, odczytaj wpisany tekst i wypisz powitanie w akapicie o id „powitanie”.

*uzupełnianie kodu · podtemat `js-dom`*

```
const pole = document.[[1]]("imie");
const imie = pole.[[2]];
document.getElementById("powitanie").[[3]] = "Witaj, " + imie;
```

- luka [[1]]: ✅ `getElementById`
- luka [[2]]: ✅ `value`
- luka [[3]]: ✅ `innerHTML` lub `textContent` lub `innerText`

> getElementById("imie") zwraca element (bez znaku #), wpisany tekst pola jest we właściwości value, a treść akapitu ustawia innerHTML (albo textContent).

### 32. Uzupełnij kod: kliknięcie przycisku ma uruchomić funkcję oblicz(), która doda liczby z dwóch pól i wypisze sumę w akapicie o id „wynik”.

*uzupełnianie kodu · podtemat `js-dom`*

```
<input type="number" id="a">
<input type="number" id="b">
<button [[1]]="[[2]]">Oblicz</button>
<p id="wynik"></p>

<script>
[[3]] oblicz() {
    const a = [[4]](document.getElementById("a").value);
    const b = Number(document.getElementById("b").value);
    document.getElementById("wynik").innerHTML = "Suma: " + (a + b);
}
</script>
```

- luka [[1]]: ✅ `onclick`
- luka [[2]]: ✅ `oblicz()` lub `oblicz();`
- luka [[3]]: ✅ `function`
- luka [[4]]: ✅ `Number` lub `parseFloat` lub `parseInt` lub `Number.parseFloat` lub `Number.parseInt`

> Atrybut onclick="oblicz()" wywołuje funkcję po kliknięciu (bez nawiasów nic by się nie wykonało). Funkcję deklaruje słowo function. Wartość pola to napis — bez Number() dodawanie skleiłoby "2" i "3" w "23".

## Podstawy C++ (4)

### 33. Co wypisze ten fragment programu z dzieleniem dwóch zmiennych int?

*ABCD (jedna odpowiedź) · podtemat `cpp-operatory`*

```
int a = 7, b = 2;
cout << a / b;
```

- **A.** ✅ 3
- **B.** 3.5
- **C.** 4
- **D.** 1

> Obie zmienne są typu int, więc dzielenie jest całkowite — część ułamkowa jest odrzucana (nie zaokrąglana). 1 to reszta: a % b.

### 34. Uzupełnij program tak, aby wypisał sumę liczb od 1 do 10 (czyli 55).

*uzupełnianie kodu · podtemat `cpp-petle`*

```
#include <iostream>
using namespace std;

int main() {
    int suma = 0;
    for (int i = 1; i [[1]] 10; i++) {
        suma [[2]] i;
    }
    [[3]] << suma << endl;
    return 0;
}
```

- luka [[1]]: ✅ `<=`
- luka [[2]]: ✅ `+=`
- luka [[3]]: ✅ `cout` lub `std::cout`

> Pętla musi objąć 10 (<=), suma rośnie o i (+=), wynik wypisuje strumień cout.

### 35. Co wypisze program z instrukcją switch?

*ABCD (jedna odpowiedź) · podtemat `cpp-warunki`*

```
int x = 2;
switch (x) {
    case 1: cout << "A";
    case 2: cout << "B";
    case 3: cout << "C"; break;
    default: cout << "D";
}
```

- **A.** ✅ BC
- **B.** B
- **C.** BCD
- **D.** ABC

> Wykonanie zaczyna się od case 2 i — bez break — przechodzi do case 3, gdzie break kończy switch.

### 36. Co wypisze program, w którym funkcja przyjmuje parametr przez referencję?

*ABCD (jedna odpowiedź) · podtemat `cpp-funkcje`*

```
void podwoj(int &a) {
    a = a * 2;
}

int main() {
    int x = 5;
    podwoj(x);
    cout << x;
}
```

- **A.** ✅ 10
- **B.** 5
- **C.** 20
- **D.** 25

> Parametr przekazany przez referencję (&) — funkcja zmienia oryginalną zmienną x. Bez & wypisałoby 5.

## Bazy danych i SQL (10)

### 37. Uzupełnij zapytanie: 5 pierwszych nazwisk uczniów klasy 3a w kolejności alfabetycznej.

*uzupełnianie kodu · podtemat `sql-select`*

```
SELECT nazwisko
FROM uczniowie
[[1]] klasa = '3a'
[[2]] BY nazwisko
[[3]] 5;
```

- luka [[1]]: ✅ `WHERE`
- luka [[2]]: ✅ `ORDER`
- luka [[3]]: ✅ `LIMIT`

> WHERE filtruje wiersze, ORDER BY sortuje (domyślnie rosnąco), LIMIT ogranicza liczbę wyników.

### 38. Uzupełnij zapytanie: liczba uczniów w każdej klasie, ale tylko dla klas liczących ponad 20 osób.

*uzupełnianie kodu · podtemat `sql-agregacja`*

```
SELECT klasa, [[1]](*) AS liczba
FROM uczniowie
[[2]] BY klasa
[[3]] COUNT(*) > 20;
```

- luka [[1]]: ✅ `COUNT`
- luka [[2]]: ✅ `GROUP`
- luka [[3]]: ✅ `HAVING`

> COUNT liczy wiersze w grupie, GROUP BY tworzy grupy, HAVING filtruje grupy (WHERE działa przed grupowaniem i nie zna COUNT).

### 39. Co zwróci złączenie uczniowie LEFT JOIN oceny ON uczniowie.id = oceny.uczen_id?

*ABCD (jedna odpowiedź) · podtemat `sql-join`*

- **A.** ✅ wszystkich uczniów; ci bez ocen dostaną NULL w kolumnach tabeli oceny
- **B.** tylko uczniów, którzy mają co najmniej jedną ocenę
- **C.** wszystkie oceny; oceny bez ucznia dostaną NULL w kolumnach tabeli uczniowie
- **D.** wszystkich uczniów, każdego w jednym wierszu, nawet jeśli ma kilka ocen

> LEFT JOIN zachowuje wszystkie wiersze lewej tabeli; brak dopasowania daje NULL. Uczeń z trzema ocenami pojawi się w trzech wierszach. Tylko dopasowane zwraca INNER JOIN, a „wszystkie oceny” — RIGHT JOIN.

### 40. Które polecenia należą do języka manipulacji danymi (DML)?

*checkboxy (kilka odpowiedzi) · podtemat `sql-dml`*

- ✅ INSERT
- ✅ UPDATE
- ✅ DELETE
- ⬜ CREATE TABLE
- ⬜ ALTER TABLE
- ⬜ DROP TABLE

> DML zmienia dane w tabelach. CREATE, ALTER i DROP zmieniają strukturę — to DDL. Uwaga: DELETE (DML) usuwa wiersze, DROP (DDL) — całą tabelę.

### 41. Dopasuj ograniczenie kolumny do jego znaczenia.

*przeciąganie par (drag & drop) · podtemat `sql-ddl`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| PRIMARY KEY | jednoznacznie identyfikuje każdy wiersz tabeli |
| FOREIGN KEY | wskazuje klucz w innej tabeli (relacja) |
| UNIQUE | wartości nie mogą się powtarzać, ale dopuszcza NULL |
| NOT NULL | kolumna musi mieć wartość |
| AUTO_INCREMENT | automatycznie nadaje kolejne numery |

> Klucz główny = UNIQUE + NOT NULL dla identyfikatora; samo UNIQUE pilnuje niepowtarzalności, ale dopuszcza NULL. Klucz obcy pilnuje spójności relacji.

### 42. Uzupełnij polecenia: utwórz tabelę książek powiązaną z tabelą autorzy, a potem dodaj do niej kolumnę rok_wydania.

*uzupełnianie kodu · podtemat `sql-ddl`*

```
CREATE [[1]] ksiazki (
  id INT PRIMARY KEY AUTO_INCREMENT,
  tytul VARCHAR(100) NOT NULL,
  autor_id INT,
  FOREIGN KEY (autor_id) [[2]] autorzy(id)
);

ALTER TABLE ksiazki [[3]] rok_wydania INT;
```

- luka [[1]]: ✅ `TABLE`
- luka [[2]]: ✅ `REFERENCES`
- luka [[3]]: ✅ `ADD` lub `ADD COLUMN`

> CREATE TABLE tworzy tabelę, klucz obcy wskazuje tabelę i kolumnę przez REFERENCES autorzy(id), a ALTER TABLE … ADD dokłada kolumnę do istniejącej tabeli.

### 43. Uzupełnij polecenie, które dopisze do tabeli uczniowie nową uczennicę: Ola Nowak z klasy 2a.

*uzupełnianie kodu · podtemat `sql-dml`*

```
[[1]] INTO uczniowie (imie, nazwisko, klasa)
[[2]] ('Ola', 'Nowak', '2a');
```

- luka [[1]]: ✅ `INSERT`
- luka [[2]]: ✅ `VALUES`

> INSERT INTO tabela (kolumny) VALUES (wartości) — wartości w tej samej kolejności co kolumny, napisy w apostrofach.

### 44. Uzupełnij zapytanie: nazwiska uczniów razem z ich ocenami (tylko uczniowie, którzy mają oceny), od najwyższej oceny.

*uzupełnianie kodu · podtemat `sql-join`*

```
SELECT uczniowie.nazwisko, oceny.ocena
FROM uczniowie
[[1]] oceny [[2]] uczniowie.id = oceny.uczen_id
ORDER BY oceny.ocena [[3]];
```

- luka [[1]]: ✅ `JOIN` lub `INNER JOIN`
- luka [[2]]: ✅ `ON`
- luka [[3]]: ✅ `DESC`

> JOIN (INNER JOIN) łączy tylko dopasowane wiersze, warunek złączenia stoi po ON, a DESC sortuje malejąco (domyślne ASC — rosnąco).

### 45. Uczeń może chodzić na wiele kółek zainteresowań, a na kółko chodzi wielu uczniów. Jak zapisać ten związek w relacyjnej bazie danych?

*ABCD (jedna odpowiedź) · podtemat `sql-projektowanie`*

- **A.** ✅ tabela pośrednicząca z kluczami obcymi do obu tabel
- **B.** klucz obcy do kółka w tabeli uczniów
- **C.** klucz obcy do ucznia w tabeli kółek
- **D.** kolumna z listą identyfikatorów kółek w tabeli uczniów

> Związek wiele-do-wielu rozbija się na dwa związki jeden-do-wielu przez tabelę łączącą (np. uczniowie_kolka). Jeden klucz obcy opisuje tylko jeden-do-wielu, a lista w kolumnie łamie 1NF.

### 46. Co oznacza polecenie GRANT SELECT ON szkola.* TO 'jan'@'localhost'; ?

*ABCD (jedna odpowiedź) · podtemat `sql-uprawnienia`*

- **A.** ✅ jan łączący się z localhost może czytać wszystkie tabele bazy szkola
- **B.** jan łączący się z dowolnego komputera może czytać wszystkie tabele bazy szkola
- **C.** jan łączący się z localhost może czytać i zmieniać wszystkie tabele bazy szkola
- **D.** jan łączący się z localhost może czytać wszystkie bazy danych na serwerze

> SELECT = tylko odczyt, szkola.* = wszystkie tabele jednej bazy (*.* oznaczałoby wszystkie bazy), a @'localhost' ogranicza konto do połączeń z tego samego komputera.

## PHP (10)

### 47. Co wypisze skrypt PHP dodający napis i liczbę?

*ABCD (jedna odpowiedź) · podtemat `php-skladnia`*

```
<?php
$a = "5";
$b = 3;
echo $a + $b;
```

- **A.** ✅ 8
- **B.** 53
- **C.** 35
- **D.** błąd TypeError

> Operator + w PHP działa na liczbach — napis "5" zostaje zamieniony na 5. Do łączenia napisów służy kropka: $a . $b dałoby 53.

### 48. Formularz wysyła pole imie metodą POST. Uzupełnij skrypt, który bezpiecznie wypisze powitanie.

*uzupełnianie kodu · podtemat `php-formularze`*

```
<?php
if (isset($_[[1]]['imie'])) {
    $imie = htmlspecialchars($_POST['imie']);
    [[2]] "Witaj, " [[3]] $imie;
}
?>
```

- luka [[1]]: ✅ `POST`
- luka [[2]]: ✅ `echo` lub `print`
- luka [[3]]: ✅ `.`

> Dane z metody POST są w $_POST, wypisuje się je echo, a napisy łączy kropka.

### 49. Dopasuj funkcję PHP do tego, co robi.

*przeciąganie par (drag & drop) · podtemat `php-funkcje-tablice`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| count() | zwraca liczbę elementów tablicy |
| strlen() | zwraca liczbę znaków (bajtów) napisu |
| isset() | sprawdza, czy zmienna istnieje i nie jest null |
| empty() | sprawdza, czy zmienna jest pusta (np. 0, "", null) |
| explode() | dzieli napis na tablicę według separatora |
| implode() | łączy elementy tablicy w jeden napis |

> explode i implode to para odwrotnych operacji: napis → tablica i tablica → napis. isset odpowiada „czy jest”, empty — „czy jest pusta”.

### 50. Uzupełnij skrypt, który łączy się z bazą, wypisuje imiona uczniów i zamyka połączenie.

*uzupełnianie kodu · podtemat `php-mysqli`*

```
<?php
$polaczenie = [[1]]("localhost", "root", "", "szkola");
$wynik = mysqli_query($polaczenie, "SELECT imie FROM uczniowie");
while ($wiersz = [[2]]($wynik)) {
    echo $wiersz['imie'] . "<br>";
}
[[3]]($polaczenie);
?>
```

- luka [[1]]: ✅ `mysqli_connect`
- luka [[2]]: ✅ `mysqli_fetch_assoc` lub `mysqli_fetch_array`
- luka [[3]]: ✅ `mysqli_close`

> mysqli_connect otwiera połączenie, mysqli_fetch_assoc pobiera kolejny wiersz jako tablicę asocjacyjną, mysqli_close je zamyka.

### 51. Które zdania o sesjach i ciasteczkach w PHP są prawdziwe?

*checkboxy (kilka odpowiedzi) · podtemat `php-sesje`*

- ✅ session_start() wywołuje się przed wysłaniem treści do przeglądarki
- ✅ dane zapisane w $_SESSION są przechowywane na serwerze
- ✅ ciasteczko z setcookie() jest przechowywane w przeglądarce
- ⬜ z $_SESSION można korzystać bez wywołania session_start()
- ⬜ ciasteczko z setcookie() jest w $_COOKIE już w tym samym wywołaniu skryptu

> Sesja = dane na serwerze + identyfikator w ciasteczku; bez session_start() tablica $_SESSION jest pusta. setcookie() tylko wysyła nagłówek — w $_COOKIE ciasteczko pojawi się dopiero przy następnym żądaniu.

### 52. Co wypisze pętla foreach po tablicy asocjacyjnej?

*ABCD (jedna odpowiedź) · podtemat `php-funkcje-tablice`*

```
<?php
$oceny = ["Ala" => 5, "Ola" => 4];
foreach ($oceny as $imie => $ocena) {
    echo $imie;
}
```

- **A.** ✅ AlaOla
- **B.** 54
- **C.** Ala5Ola4
- **D.** 01

> W foreach ($tablica as $klucz => $wartosc) zmienna $imie dostaje klucze tablicy asocjacyjnej, a $ocena — wartości.

### 53. W której superglobalnej tablicy PHP znajdują się informacje o plikach przesłanych formularzem (enctype="multipart/form-data")? Wpisz jej nazwę.

*krótka odpowiedź · podtemat `php-pliki`*

✅ Akceptowane: `$_FILES`, `_FILES`, `$_FILES[]`

> $_FILES zawiera nazwę, typ, rozmiar, ścieżkę tymczasową i kod błędu przesłanego pliku.

### 54. Jak długo będzie ważne ciasteczko ustawione tym poleceniem?

*ABCD (jedna odpowiedź) · podtemat `php-sesje`*

```
<?php
setcookie("motyw", "ciemny", time() + 3600);
```

- **A.** ✅ godzinę
- **B.** minutę
- **C.** dobę
- **D.** do zamknięcia przeglądarki

> Trzeci argument to moment wygaśnięcia w sekundach: time() + 3600 s = za godzinę. Bez tego argumentu ciasteczko znika po zamknięciu przeglądarki, a doba to 86400 s.

### 55. Użytkownik klika „Wyloguj”. Która funkcja niszczy całą jego sesję na serwerze?

*ABCD (jedna odpowiedź) · podtemat `php-sesje`*

- **A.** ✅ session_destroy()
- **B.** session_unset()
- **C.** session_abort()
- **D.** session_reset()

> session_destroy() usuwa sesję z serwera. session_unset() tylko czyści zmienne w $_SESSION (sesja dalej istnieje), session_abort() porzuca niezapisane zmiany, a session_reset() przywraca ich wcześniejsze wartości.

### 56. Dopasuj tablicę superglobalną PHP do danych, które zawiera.

*przeciąganie par (drag & drop) · podtemat `php-formularze`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| $_GET | parametry przekazane w adresie URL po znaku ? |
| $_POST | pola formularza wysłanego w treści żądania |
| $_SESSION | dane zapamiętane dla użytkownika między podstronami, np. login |
| $_COOKIE | wartości ciasteczek dołączone do żądania |
| $_SERVER | informacje o żądaniu i serwerze, np. adres IP klienta |

> $_GET — dane z adresu, $_POST — z treści żądania (formularz), $_SESSION — dane sesji (po session_start()), $_COOKIE — ciasteczka, $_SERVER — m.in. REMOTE_ADDR, REQUEST_METHOD.

## Bezpieczeństwo aplikacji (4)

### 57. W polu logowania ktoś wpisuje: ' OR '1'='1 i loguje się bez hasła. Na jaką podatność trafił?

*ABCD (jedna odpowiedź) · podtemat `sec-sqli`*

- **A.** ✅ SQL injection
- **B.** XSS
- **C.** CSRF
- **D.** brute force

> Wpisany tekst zmienił treść zapytania SQL (warunek zawsze prawdziwy) — dane doklejono do zapytania zamiast przekazać jako parametr. XSS wstrzykuje skrypt do strony, CSRF wykonuje akcję w imieniu zalogowanego.

### 58. Uzupełnij zapytanie przygotowane (prepared statement), które chroni przed SQL injection.

*uzupełnianie kodu · podtemat `sec-sqli`*

```
<?php
$stmt = mysqli_prepare($conn, "SELECT * FROM uzytkownicy WHERE login = [[1]]");
mysqli_stmt_bind_param($stmt, "[[2]]", $login);
mysqli_stmt_execute($stmt);
?>
```

- luka [[1]]: ✅ `?`
- luka [[2]]: ✅ `s`

> Znak ? to miejsce na parametr; "s" oznacza, że parametr jest napisem (i — liczba całkowita, d — zmiennoprzecinkowa).

### 59. Które funkcje PHP są właściwe do bezpiecznego zapisu i sprawdzania haseł użytkowników?

*checkboxy (kilka odpowiedzi) · podtemat `sec-hasla`*

- ✅ password_hash()
- ✅ password_verify()
- ⬜ md5()
- ⬜ hash('sha256', ...)
- ⬜ base64_encode()

> password_hash tworzy skrót z solą (bcrypt/Argon2), password_verify go sprawdza. MD5 i SHA-256 są za szybkie i bez soli, a base64 to tylko kodowanie — da się je odwrócić.

### 60. Komentarz użytkownika jest wypisywany na stronie. Której funkcji PHP użyć, aby wpisany kod <script> nie wykonał się w przeglądarce innych osób?

*ABCD (jedna odpowiedź) · podtemat `sec-xss`*

- **A.** ✅ htmlspecialchars()
- **B.** addslashes()
- **C.** mysqli_real_escape_string()
- **D.** trim()

> htmlspecialchars zamienia < > & " na encje, więc przeglądarka wyświetli kod jako tekst — to ochrona przed XSS. addslashes i mysqli_real_escape_string zabezpieczają napis dla SQL, nie dla HTML.
