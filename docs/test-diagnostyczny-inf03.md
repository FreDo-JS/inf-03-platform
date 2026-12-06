# Test diagnostyczny INF.03 — pytania z odpowiedziami

60 pytań opartych na teorii podpiętej do podtematów INF.03. Przy każdym pytaniu: dział, podtemat (z którego pliku teorii pochodzi), typ, poprawna odpowiedź ✅ i wyjaśnienie — uczeń widzi je po oddaniu testu.

> Plik generowany z `scripts/testy/diagnostyczny-inf03.mjs` — poprawki wprowadzaj tam i uruchom skrypt ponownie.
> W tym podglądzie poprawna odpowiedź stoi na pozycji A. W teście (`supabase/049_test_diagnostyczny_inf03.sql`) kolejność opcji jest wylosowana, a poprawne rozkładają się równo między A–D.
> Błędne odpowiedzi są celowo bliskie poprawnej (typowe pomyłki, sąsiednie pojęcia), ale tylko jedna odpowiedź jest prawdziwa.

## Rozkład

| Dział | Pytań |
|---|---|
| Przygotowanie do zawodu programisty | 8 |
| Multimedia i projekt strony | 5 |
| Grafika komputerowa (GIMP) | 6 |
| CMS | 4 |
| Algorytmy i programowanie strukturalne | 8 |
| Podstawy C++ | 8 |
| Bazy danych i SQL | 10 |
| PHP | 7 |
| Bezpieczeństwo aplikacji | 4 |

| Typ pytania | Pytań |
|---|---|
| ABCD (jedna odpowiedź) | 28 |
| krótka odpowiedź | 6 |
| przeciąganie par (drag & drop) | 8 |
| checkboxy (kilka odpowiedzi) | 9 |
| uzupełnianie kodu | 9 |

Działy INF.03 **bez notatek z teorią** (na razie tylko linki): BHP, HTML i CSS, JavaScript, Administracja serwerem WWW, Dokumentacja i wdrożenie, Język angielski zawodowy — nie mają pytań w tej wersji.

## Przygotowanie do zawodu programisty (8)

### 1. Ile wynosi liczba 2F₁₆ zapisana w systemie dziesiętnym?

*ABCD (jedna odpowiedź) · podtemat `pod-liczby`*

- **A.** ✅ 47
- **B.** 45
- **C.** 37
- **D.** 57

> 2·16 + F·1 = 32 + 15 = 47. Pułapki: F to 15 (nie 13), a pierwsza cyfra waży 16, nie 10.

### 2. Zapisz liczbę dziesiętną 25 w systemie dwójkowym (same cyfry, bez spacji).

*krótka odpowiedź · podtemat `pod-liczby`*

✅ Akceptowane: `11001`, `00011001`

> 25 = 16 + 8 + 1 → 11001₂.

### 3. Jak wygląda liczba −1 zapisana w 8-bitowym kodzie U2?

*ABCD (jedna odpowiedź) · podtemat `pod-liczby`*

- **A.** ✅ 11111111
- **B.** 11111110
- **C.** 10000001
- **D.** 10000000

> U2: odwracamy bity liczby 1 (00000001 → 11111110 — to jest dopiero U1) i dodajemy 1 → 11111111. 10000001 to znak-moduł, 10000000 to −128.

### 4. Podaj wynik iloczynu logicznego (AND) liczb binarnych 1011 i 0110. Zapisz 4 bity.

*krótka odpowiedź · podtemat `pod-binarne`*

✅ Akceptowane: `0010`

> AND daje 1 tylko tam, gdzie oba bity są 1: 1011 AND 0110 = 0010 (OR dałby 1111, XOR — 1101).

### 5. Przeciągnij numer portu do protokołu, który go domyślnie używa.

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

### 6. Ile adresów można przydzielić hostom w podsieci z maską /26 (255.255.255.192)?

*ABCD (jedna odpowiedź) · podtemat `pod-adresacja`*

- **A.** ✅ 62
- **B.** 64
- **C.** 63
- **D.** 30

> Na hosty zostaje 32 − 26 = 6 bitów: 2⁶ = 64 adresy, minus adres sieci i adres rozgłoszeniowy = 62.

### 7. Które z poniższych informacji są danymi osobowymi w rozumieniu RODO?

*checkboxy (kilka odpowiedzi) · podtemat `pod-dane-osobowe`*

- ✅ numer PESEL ucznia
- ✅ służbowy adres e-mail jan.kowalski@szkola.pl
- ✅ nagranie głosu, po którym da się rozpoznać osobę
- ⬜ NIP i adres siedziby spółki z o.o.
- ⬜ statystyka: 52% uczniów szkoły dojeżdża autobusem

> Dane osobowe dotyczą osoby fizycznej, którą da się zidentyfikować — także służbowy e-mail z imieniem i nazwiskiem. Dane spółki (osoby prawnej) i zbiorcze statystyki nimi nie są.

### 8. Uczeń dostał e-mail „z banku” z linkiem do potwierdzenia logowania pod adresem bank-pl.secure-login.com. Jak nazywa się ten rodzaj ataku?

*ABCD (jedna odpowiedź) · podtemat `pod-cyber`*

- **A.** ✅ phishing
- **B.** pharming
- **C.** vishing
- **D.** smishing

> Phishing to fałszywa wiadomość (tu e-mail) z linkiem do podrobionej strony. Vishing idzie telefonem, smishing SMS-em, a pharming podmienia adres w DNS — wtedy wpisany poprawny adres prowadzi na fałszywą stronę.

## Multimedia i projekt strony (5)

### 9. Uzupełnij kod tak, aby film miał przyciski sterowania, a przeglądarka znała typ pliku.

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

### 10. Który z formatów zapisu dźwięku stosuje kompresję stratną?

*ABCD (jedna odpowiedź) · podtemat `mm-formaty`*

- **A.** ✅ MP3
- **B.** FLAC
- **C.** WAV
- **D.** ALAC

> MP3 usuwa część informacji (stratnie). FLAC i ALAC to kompresja bezstratna, a WAV to zwykle dźwięk nieskompresowany.

### 11. Film w tle strony ma startować sam, bez kliknięcia. Które atrybuty elementu video są do tego potrzebne, żeby przeglądarka nie zablokowała odtwarzania?

*checkboxy (kilka odpowiedzi) · podtemat `mm-osadzanie`*

- ✅ autoplay
- ✅ muted
- ⬜ controls
- ⬜ preload="auto"
- ⬜ poster

> Przeglądarki pozwalają na autoodtwarzanie tylko wyciszonego filmu: autoplay + muted. preload mówi tylko, ile danych pobrać z wyprzedzeniem, poster to obrazek przed startem.

### 12. Jaki minimalny współczynnik kontrastu tekstu do tła wymaga WCAG (poziom AA) dla zwykłego tekstu?

*ABCD (jedna odpowiedź) · podtemat `mm-barwy`*

- **A.** ✅ 4,5 : 1
- **B.** 3 : 1
- **C.** 7 : 1
- **D.** 4 : 1

> WCAG AA: 4,5:1 dla zwykłego tekstu, 3:1 tylko dla dużego. 7:1 to poziom AAA.

### 13. Dopasuj element CSS do jego roli w animacji.

*przeciąganie par (drag & drop) · podtemat `mm-animacje`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| @keyframes | definiuje kolejne stany animacji |
| animation-duration | czas trwania jednego cyklu |
| animation-delay | czas oczekiwania przed startem animacji |
| animation-iteration-count | liczba powtórzeń animacji |
| transition | płynne przejście przy zmianie wartości właściwości |

> @keyframes opisuje klatki, animation-duration — długość cyklu, animation-delay — opóźnienie startu, iteration-count — powtórzenia; transition animuje zmianę wartości (np. przy :hover).

## Grafika komputerowa (GIMP) (6)

### 14. Zdjęcie ma wymiary 3000 × 2000 pikseli. Jaki będzie rozmiar wydruku w rozdzielczości 300 DPI?

*ABCD (jedna odpowiedź) · podtemat `gfx-rozdzielczosc`*

- **A.** ✅ 10 × 6,67 cala
- **B.** 10 × 6,67 cm
- **C.** 12,5 × 8,33 cala
- **D.** 25,4 × 16,93 cala

> DPI to punkty na CAL: 3000/300 = 10 cali, 2000/300 ≈ 6,67 cala (to ok. 25,4 × 16,9 cm). 12,5 × 8,33 cala wyszłoby przy 240 DPI.

### 15. Dopasuj format pliku graficznego do jego najważniejszej cechy.

*przeciąganie par (drag & drop) · podtemat `gfx-formaty`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| JPG | kompresja stratna, bez przezroczystości |
| PNG | kompresja bezstratna i pełny kanał alfa |
| GIF | animacja i paleta najwyżej 256 kolorów |
| SVG | opis wektorowy zapisany w XML |

> JPG — zdjęcia (stratnie), PNG — bezstratnie z kanałem alfa, GIF — animacje z paletą 256 barw, SVG — grafika wektorowa (tekst XML).

### 16. Które cechy dotyczą grafiki wektorowej?

*checkboxy (kilka odpowiedzi) · podtemat `gfx-raster-wektor`*

- ✅ można ją powiększać bez utraty jakości
- ✅ obraz jest opisany obiektami: liniami, krzywymi, figurami
- ✅ dla prostego logo plik jest zwykle mniejszy niż bitmapa
- ⬜ jakość zależy od rozdzielczości, w jakiej zapisano plik
- ⬜ przy dużym powiększeniu widać schodkowanie krawędzi

> Wektor = opis matematyczny obiektów, rysowany od nowa w każdej skali. Zależność od rozdzielczości i „schodki” (pikseloza) to cechy grafiki rastrowej.

### 17. Grafika ma trafić do drukarni na ulotki. W jakim trybie barw powinna być przygotowana?

*ABCD (jedna odpowiedź) · podtemat `gfx-barwy`*

- **A.** ✅ CMYK
- **B.** RGB
- **C.** sRGB
- **D.** indeksowanym (paleta)

> Druk korzysta z farb: cyjan, magenta, żółty, czarny — model subtraktywny CMYK. RGB i jego odmiana sRGB to światło ekranu.

### 18. W GIMP-ie zamalowujesz fragment maski warstwy na czarno. Co stanie się z tym fragmentem warstwy?

*ABCD (jedna odpowiedź) · podtemat `gfx-zaznaczenia`*

- **A.** ✅ zostanie ukryty, ale jego piksele pozostaną nienaruszone
- **B.** zostanie trwale usunięty z warstwy
- **C.** stanie się półprzezroczysty (krycie 50%)
- **D.** zostanie zamalowany na czarno na samej warstwie

> Na masce czarny ukrywa, biały odsłania, a szarości dają częściową przezroczystość. Maska nie niszczy pikseli — zamalowanie jej na biało przywróci fragment.

### 19. Ile najwięcej kolorów może zawierać jedna klatka obrazu w formacie GIF? Podaj liczbę.

*krótka odpowiedź · podtemat `gfx-formaty`*

✅ Akceptowane: `256`

> GIF używa palety indeksowanej o maksymalnie 256 kolorach (8 bitów).

## CMS (4)

### 20. W którym pliku WordPress przechowuje dane połączenia z bazą danych (nazwa bazy, użytkownik, hasło)?

*ABCD (jedna odpowiedź) · podtemat `cms-instalacja`*

- **A.** ✅ wp-config.php
- **B.** wp-settings.php
- **C.** wp-load.php
- **D.** configuration.php

> WordPress: wp-config.php. wp-settings.php i wp-load.php to pliki rdzenia ładujące WordPressa, a configuration.php to odpowiednik w Joomli.

### 21. Dopasuj rolę użytkownika WordPressa do jej uprawnień.

*przeciąganie par (drag & drop) · podtemat `cms-tresci`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| Administrator | zarządza całą witryną, wtyczkami i użytkownikami |
| Redaktor | publikuje i edytuje także wpisy innych osób |
| Autor | publikuje i edytuje tylko własne wpisy |
| Współpracownik | pisze wpisy, ale nie może ich opublikować |
| Subskrybent | może tylko zarządzać swoim profilem |

> Role WordPressa mają rosnące uprawnienia: Subskrybent → Współpracownik → Autor → Redaktor → Administrator.

### 22. Co należy zrobić PRZED aktualizacją WordPressa i wtyczek na działającej stronie?

*checkboxy (kilka odpowiedzi) · podtemat `cms-aktualizacje`*

- ✅ kopię zapasową plików strony (motywy, wtyczki, media)
- ✅ kopię zapasową bazy danych
- ⬜ usunąć wp-config.php, żeby aktualizacja utworzyła go od nowa
- ⬜ wyłączyć certyfikat SSL na czas aktualizacji

> Pełna kopia to pliki i baza — dopiero wtedy da się cofnąć nieudaną aktualizację. Usunięcie wp-config.php zerwałoby połączenie z bazą, a SSL nie ma związku z aktualizacją.

### 23. Treść „O nas” ma być stale dostępna w menu, bez daty publikacji i kategorii. Jak ją dodać w WordPressie?

*ABCD (jedna odpowiedź) · podtemat `cms-tresci`*

- **A.** ✅ jako stronę
- **B.** jako wpis
- **C.** jako wpis przypięty na górze bloga
- **D.** jako stronę archiwum kategorii

> Strony są statyczne i hierarchiczne. Wpisy — także przypięte — mają datę, kategorie i tagi, a archiwum kategorii to lista wpisów.

## Algorytmy i programowanie strukturalne (8)

### 24. Uzupełnij funkcję liczącą NWD algorytmem Euklidesa (wersja z resztą z dzielenia).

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

### 25. Jaki warunek musi spełniać tablica, żeby można było w niej zastosować wyszukiwanie binarne?

*ABCD (jedna odpowiedź) · podtemat `alg-wyszukiwanie`*

- **A.** ✅ musi być posortowana
- **B.** jej rozmiar musi być potęgą dwójki
- **C.** nie może zawierać powtórzeń
- **D.** musi mieć parzystą liczbę elementów

> Wyszukiwanie binarne odrzuca połowę zakresu na podstawie porównania ze środkiem — to ma sens tylko dla danych uporządkowanych. Rozmiar i powtórzenia nie mają znaczenia.

### 26. Jaka jest pesymistyczna złożoność czasowa sortowania bąbelkowego tablicy n-elementowej?

*ABCD (jedna odpowiedź) · podtemat `alg-zlozonosc`*

- **A.** ✅ O(n²)
- **B.** O(n log n)
- **C.** O(n)
- **D.** O(n³)

> Dwie zagnieżdżone pętle po n elementach → rząd n² porównań. O(n log n) mają sortowanie przez scalanie i (średnio) szybkie.

### 27. Tablica ma postać [5, 1, 4, 2]. Jak wygląda po PIERWSZYM przebiegu sortowania bąbelkowego rosnąco? Wpisz liczby oddzielone przecinkami.

*krótka odpowiedź · podtemat `alg-sortowanie`*

✅ Akceptowane: `1, 4, 2, 5`, `1,4,2,5`, `[1, 4, 2, 5]`, `1 4 2 5`

> Porównujemy sąsiadów: (5,1)→zamiana, (5,4)→zamiana, (5,2)→zamiana. Największy element „wypływa” na koniec: 1, 4, 2, 5.

### 28. Dopasuj kształt bloku w schemacie blokowym do jego znaczenia.

*przeciąganie par (drag & drop) · podtemat `alg-schematy`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| owal | początek lub koniec algorytmu |
| prostokąt | operacja (np. przypisanie, obliczenie) |
| romb | warunek — decyzja tak/nie |
| równoległobok | wprowadzenie lub wyprowadzenie danych |

> Standardowe symbole schematów blokowych: owal (start/stop), prostokąt (operacja), romb (warunek), równoległobok (we/wy).

### 29. Co musi zawierać specyfikacja zadania algorytmicznego?

*ABCD (jedna odpowiedź) · podtemat `alg-analiza`*

- **A.** ✅ opis danych wejściowych i oczekiwanych wyników
- **B.** opis danych wejściowych i listę kroków algorytmu
- **C.** listę kroków algorytmu i schemat blokowy
- **D.** opis wyników i wybrany język programowania

> Specyfikacja mówi CO ma zrobić algorytm (dane z warunkami i wynik), a nie JAK — kroki i schemat to już sam algorytm.

### 30. Które praktyki są zgodne z zasadami programowania strukturalnego i czytelnego kodu?

*checkboxy (kilka odpowiedzi) · podtemat `alg-strukturalne`*

- ✅ znaczące nazwy zmiennych, np. sumaOcen zamiast x
- ✅ podział programu na krótkie funkcje z parametrami
- ✅ konsekwentne wcięcia bloków kodu
- ⬜ zmienne globalne zamiast przekazywania parametrów
- ⬜ skok do innego miejsca programu instrukcją goto

> Programowanie strukturalne: sekwencja, wybór, iteracja i funkcje komunikujące się przez parametry — bez goto i bez wspólnych zmiennych globalnych.

### 31. Sprawdzając, czy liczba n jest pierwsza, do jakiej NAJMNIEJSZEJ wartości wystarczy szukać jej dzielników, żeby wynik był zawsze poprawny?

*ABCD (jedna odpowiedź) · podtemat `alg-liczbowe`*

- **A.** ✅ √n
- **B.** n / 2
- **C.** n − 1
- **D.** log₂ n

> Gdyby n = a·b i oba dzielniki były większe od √n, iloczyn przekroczyłby n — więc wystarczy √n. Granice n/2 i n−1 też dają dobry wynik, ale nie są najmniejsze; log₂ n jest za mała (np. dla 25).

## Podstawy C++ (8)

### 32. Co wypisze ten fragment programu z dzieleniem dwóch zmiennych int?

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

### 33. Uzupełnij program tak, aby wypisał sumę liczb od 1 do 10 (czyli 55).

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

### 34. Co wypisze program z instrukcją switch?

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

### 35. Co wypisze program, w którym funkcja przyjmuje parametr przez referencję?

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

### 36. Które zapisy poprawnie deklarują tablicę w C++?

*checkboxy (kilka odpowiedzi) · podtemat `cpp-tablice`*

- ✅ int t[5];
- ✅ int t[] = {1, 2, 3};
- ✅ int t[2][3];
- ⬜ int t[3] = {1, 2, 3, 4};
- ⬜ int t(5);

> {1,2,3,4} ma za dużo elementów dla tablicy 3-elementowej (błąd kompilacji), a int t(5) to zwykła zmienna o wartości 5, nie tablica.

### 37. Która cecha dotyczy konstruktora klasy w C++?

*ABCD (jedna odpowiedź) · podtemat `cpp-obiekty`*

- **A.** ✅ ma nazwę klasy, nie ma typu zwracanego i można go przeciążać
- **B.** ma nazwę klasy i zwraca typ void
- **C.** ma nazwę klasy poprzedzoną tyldą (~)
- **D.** ma nazwę klasy, ale w klasie może być tylko jeden

> Konstruktor nie ma żadnego typu zwracanego (nawet void) i można zdefiniować kilka wersji z różnymi parametrami. Nazwa z tyldą to destruktor.

### 38. Dopasuj operator C++ do jego znaczenia.

*przeciąganie par (drag & drop) · podtemat `cpp-operatory`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| % | reszta z dzielenia całkowitego |
| && | prawda, gdy oba warunki są prawdziwe |
| || | prawda, gdy choć jeden warunek jest prawdziwy |
| == | porównanie: czy wartości są równe |
| = | przypisanie wartości do zmiennej |

> Częsty błąd: = to przypisanie, == to porównanie. && to koniunkcja (i), || — alternatywa (lub).

### 39. Co wypisze program operujący na wskaźniku?

*ABCD (jedna odpowiedź) · podtemat `cpp-wskazniki`*

```
int a = 5;
int *p = &a;
*p = 8;
cout << a;
```

- **A.** ✅ 8
- **B.** 5
- **C.** 13
- **D.** adres zmiennej a

> p wskazuje na a; zapis *p = 8 zmienia wartość pod tym adresem, czyli zmienną a. Adres wypisałoby cout << p.

## Bazy danych i SQL (10)

### 40. Uzupełnij zapytanie: 5 pierwszych nazwisk uczniów klasy 3a w kolejności alfabetycznej.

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

### 41. Uzupełnij zapytanie: liczba uczniów w każdej klasie, ale tylko dla klas liczących ponad 20 osób.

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

### 42. Co zwróci złączenie uczniowie LEFT JOIN oceny ON uczniowie.id = oceny.uczen_id?

*ABCD (jedna odpowiedź) · podtemat `sql-join`*

- **A.** ✅ wszystkich uczniów; ci bez ocen dostaną NULL w kolumnach tabeli oceny
- **B.** tylko uczniów, którzy mają co najmniej jedną ocenę
- **C.** wszystkie oceny; oceny bez ucznia dostaną NULL w kolumnach tabeli uczniowie
- **D.** wszystkich uczniów, każdego w jednym wierszu, nawet jeśli ma kilka ocen

> LEFT JOIN zachowuje wszystkie wiersze lewej tabeli; brak dopasowania daje NULL. Uczeń z trzema ocenami pojawi się w trzech wierszach. Tylko dopasowane zwraca INNER JOIN, a „wszystkie oceny” — RIGHT JOIN.

### 43. Które polecenia należą do języka manipulacji danymi (DML)?

*checkboxy (kilka odpowiedzi) · podtemat `sql-dml`*

- ✅ INSERT
- ✅ UPDATE
- ✅ DELETE
- ⬜ CREATE TABLE
- ⬜ ALTER TABLE
- ⬜ DROP TABLE

> DML zmienia dane w tabelach. CREATE, ALTER i DROP zmieniają strukturę — to DDL. Uwaga: DELETE (DML) usuwa wiersze, DROP (DDL) — całą tabelę.

### 44. Co zrobi polecenie UPDATE uczniowie SET klasa = '4a'; (bez klauzuli WHERE) wykonane na serwerze MySQL z ustawieniami domyślnymi?

*ABCD (jedna odpowiedź) · podtemat `sql-dml`*

- **A.** ✅ zmieni klasę wszystkim uczniom w tabeli
- **B.** zmieni klasę tylko w pierwszym wierszu tabeli
- **C.** zwróci błąd, bo UPDATE wymaga klauzuli WHERE
- **D.** zmieni klasę tylko uczniom bez przypisanej klasy (NULL)

> Brak WHERE = operacja na wszystkich wierszach. Dlatego UPDATE i DELETE zawsze pisze się z warunkiem.

### 45. Dopasuj ograniczenie kolumny do jego znaczenia.

*przeciąganie par (drag & drop) · podtemat `sql-ddl`*

| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |
|---|---|
| PRIMARY KEY | jednoznacznie identyfikuje każdy wiersz tabeli |
| FOREIGN KEY | wskazuje klucz w innej tabeli (relacja) |
| UNIQUE | wartości nie mogą się powtarzać, ale dopuszcza NULL |
| NOT NULL | kolumna musi mieć wartość |
| AUTO_INCREMENT | automatycznie nadaje kolejne numery |

> Klucz główny = UNIQUE + NOT NULL dla identyfikatora; samo UNIQUE pilnuje niepowtarzalności, ale dopuszcza NULL. Klucz obcy pilnuje spójności relacji.

### 46. Uzupełnij definicję tabeli książek powiązanej z tabelą autorzy.

*uzupełnianie kodu · podtemat `sql-ddl`*

```
CREATE TABLE ksiazki (
  id INT [[1]] KEY AUTO_INCREMENT,
  tytul VARCHAR(100) NOT [[2]],
  autor_id INT,
  FOREIGN KEY (autor_id) [[3]] autorzy(id)
);
```

- luka [[1]]: ✅ `PRIMARY`
- luka [[2]]: ✅ `NULL`
- luka [[3]]: ✅ `REFERENCES`

> PRIMARY KEY dla identyfikatora, NOT NULL dla wymaganego tytułu, FOREIGN KEY … REFERENCES tabela(kolumna).

### 47. Uczeń może chodzić na wiele kółek zainteresowań, a na kółko chodzi wielu uczniów. Jak zapisać ten związek w relacyjnej bazie danych?

*ABCD (jedna odpowiedź) · podtemat `sql-projektowanie`*

- **A.** ✅ tabela pośrednicząca z kluczami obcymi do obu tabel
- **B.** klucz obcy do kółka w tabeli uczniów
- **C.** klucz obcy do ucznia w tabeli kółek
- **D.** kolumna z listą identyfikatorów kółek w tabeli uczniów

> Związek wiele-do-wielu rozbija się na dwa związki jeden-do-wielu przez tabelę łączącą (np. uczniowie_kolka). Jeden klucz obcy opisuje tylko jeden-do-wielu, a lista w kolumnie łamie 1NF.

### 48. Co oznacza polecenie GRANT SELECT ON szkola.* TO 'jan'@'localhost'; ?

*ABCD (jedna odpowiedź) · podtemat `sql-uprawnienia`*

- **A.** ✅ jan łączący się z localhost może czytać wszystkie tabele bazy szkola
- **B.** jan łączący się z dowolnego komputera może czytać wszystkie tabele bazy szkola
- **C.** jan łączący się z localhost może czytać i zmieniać wszystkie tabele bazy szkola
- **D.** jan łączący się z localhost może czytać wszystkie bazy danych na serwerze

> SELECT = tylko odczyt, szkola.* = wszystkie tabele jednej bazy (*.* oznaczałoby wszystkie bazy), a @'localhost' ogranicza konto do połączeń z tego samego komputera.

### 49. Podaj nazwę funkcji agregującej SQL, która zwraca średnią wartość kolumny.

*krótka odpowiedź · podtemat `sql-agregacja`*

✅ Akceptowane: `AVG`, `AVG()`

> AVG — średnia, SUM — suma, COUNT — liczba, MIN/MAX — wartości skrajne.

## PHP (7)

### 50. Co wypisze skrypt PHP dodający napis i liczbę?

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

### 51. Formularz wysyła pole imie metodą POST. Uzupełnij skrypt, który bezpiecznie wypisze powitanie.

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

### 52. Dopasuj funkcję PHP do tego, co robi.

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

### 53. Uzupełnij skrypt, który łączy się z bazą, wypisuje imiona uczniów i zamyka połączenie.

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

### 54. Które zdania o sesjach i ciasteczkach w PHP są prawdziwe?

*checkboxy (kilka odpowiedzi) · podtemat `php-sesje`*

- ✅ session_start() wywołuje się przed wysłaniem treści do przeglądarki
- ✅ dane zapisane w $_SESSION są przechowywane na serwerze
- ✅ ciasteczko z setcookie() jest przechowywane w przeglądarce
- ⬜ z $_SESSION można korzystać bez wywołania session_start()
- ⬜ ciasteczko z setcookie() jest w $_COOKIE już w tym samym wywołaniu skryptu

> Sesja = dane na serwerze + identyfikator w ciasteczku; bez session_start() tablica $_SESSION jest pusta. setcookie() tylko wysyła nagłówek — w $_COOKIE ciasteczko pojawi się dopiero przy następnym żądaniu.

### 55. Co wypisze pętla foreach po tablicy asocjacyjnej?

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

### 56. W której superglobalnej tablicy PHP znajdują się informacje o plikach przesłanych formularzem (enctype="multipart/form-data")? Wpisz jej nazwę.

*krótka odpowiedź · podtemat `php-pliki`*

✅ Akceptowane: `$_FILES`, `_FILES`, `$_FILES[]`

> $_FILES zawiera nazwę, typ, rozmiar, ścieżkę tymczasową i kod błędu przesłanego pliku.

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
