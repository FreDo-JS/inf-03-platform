// Test diagnostyczny INF.03 — zakładka Teoria (migracje 048 i 049).
//
// 60 pytań opartych na teorii podpiętej do podtematów mapy INF.03 (scripts/teoria/<dział>/<podtemat>.md).
// Każde pytanie wskazuje podtemat, z którego pochodzi — wynik rozbija się na działy, a uczeń dostaje
// listę podtematów do powtórki z przyciskiem do teorii.
//
// Zasada pisania odpowiedzi (prośba nauczyciela): błędne odpowiedzi mają być BLISKO poprawnej — typowe
// pomyłki, sąsiednie pojęcia, ten sam format — ale tylko jedna może być prawdziwa. Unikaj:
//   - dystraktorów „z kosmosu” (odpada bez wiedzy),
//   - opcji, które są prawdziwe w innym kontekście, a pytanie go nie wyklucza (np. „wystarczy do n/2”
//     przy pytaniu o liczby pierwsze — też działa, więc pytamy o NAJMNIEJSZĄ granicę),
//   - poprawnej odpowiedzi wyraźnie dłuższej i dokładniejszej od reszty.
//
// Typy (odpowiadają typom pytań platformy):
//   zamkniete    → closed   — ABCD, jedna poprawna; opcjonalny `kod` pokazywany pod treścią
//   wielokrotne  → multi    — checkboxy, poprawnych od 1 do n−1
//   luki         → gaps     — uzupełnianie kodu, markery [[1]], [[2]]…, warianty odpowiedzi na lukę
//   pary         → matching — przeciąganie (drag & drop) par
//   otwarte      → input    — krótka odpowiedź wpisywana, lista akceptowanych wariantów
//
// Podział (ustalony z nauczycielem): podstawy 5, HTML i CSS 6, multimedia 5, GIMP 4, CMS 4, algorytmy 4,
// JavaScript 4, C++ 4, SQL 10 (5 teoria + 5 do wpisania), PHP 10 (7 praktyka + 3 teoria), bezpieczeństwo 4.
// HTML/CSS i JS: pół na pół teoria i praktyka (luki w kodzie). Uczeń dostaje pytania w losowej kolejności.
//
// Uruchom:  node scripts/testy/diagnostyczny-inf03.mjs
//   → sprawdza pytania, zapisuje supabase/049_test_diagnostyczny_inf03.sql (dane testu) i
//     docs/test-diagnostyczny-inf03.md (podgląd z odpowiedziami dla nauczyciela).

import { existsSync, mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

export const ID_TESTU = "inf03";
export const TYTUL = "Test diagnostyczny INF.03";
export const PLIK_SQL = "049_test_diagnostyczny_inf03.sql";

export const DZIALY = {
  podstawy: "Przygotowanie do zawodu programisty",
  "html-css": "HTML i CSS",
  multimedia: "Multimedia i projekt strony",
  grafika: "Grafika komputerowa (GIMP)",
  cms: "CMS",
  algorytmy: "Algorytmy i programowanie strukturalne",
  javascript: "JavaScript",
  cpp: "Podstawy C++",
  sql: "Bazy danych i SQL",
  php: "PHP",
  bezpieczenstwo: "Bezpieczeństwo aplikacji",
};

export const PYTANIA = [
  // ===================================================================== PODSTAWY (5)
  {
    dzial: "podstawy", podtemat: "pod-liczby", typ: "zamkniete",
    text: "Ile wynosi liczba 2F₁₆ zapisana w systemie dziesiętnym?",
    opcje: ["47", "45", "37", "57"],
    poprawna: "47",
    wyjasnienie: "2·16 + F·1 = 32 + 15 = 47. Pułapki: F to 15 (nie 13), a pierwsza cyfra waży 16, nie 10.",
  },
  {
    dzial: "podstawy", podtemat: "pod-binarne", typ: "otwarte",
    text: "Podaj wynik iloczynu logicznego (AND) liczb binarnych 1011 i 0110. Zapisz 4 bity.",
    akceptowane: ["0010"],
    wyjasnienie: "AND daje 1 tylko tam, gdzie oba bity są 1: 1011 AND 0110 = 0010 (OR dałby 1111, XOR — 1101).",
  },
  {
    dzial: "podstawy", podtemat: "pod-sieci", typ: "pary",
    text: "Przeciągnij numer portu do protokołu, który go domyślnie używa.",
    pary: [["HTTP", "80"], ["HTTPS", "443"], ["DNS", "53"], ["SSH", "22"], ["FTP", "21"], ["SMTP", "25"]],
    wyjasnienie: "Porty dobrze znane: FTP 21, SSH 22, SMTP 25, DNS 53, HTTP 80, HTTPS 443.",
  },
  {
    dzial: "podstawy", podtemat: "pod-adresacja", typ: "zamkniete",
    text: "Ile adresów można przydzielić hostom w podsieci z maską /26 (255.255.255.192)?",
    opcje: ["62", "64", "63", "30"],
    poprawna: "62",
    wyjasnienie: "Na hosty zostaje 32 − 26 = 6 bitów: 2⁶ = 64 adresy, minus adres sieci i adres rozgłoszeniowy = 62.",
  },
  {
    dzial: "podstawy", podtemat: "pod-dane-osobowe", typ: "wielokrotne",
    text: "Które z poniższych informacji są danymi osobowymi w rozumieniu RODO?",
    opcje: [
      "numer PESEL ucznia",
      "służbowy adres e-mail jan.kowalski@szkola.pl",
      "nagranie głosu, po którym da się rozpoznać osobę",
      "NIP i adres siedziby spółki z o.o.",
      "statystyka: 52% uczniów szkoły dojeżdża autobusem",
    ],
    poprawne: ["numer PESEL ucznia", "służbowy adres e-mail jan.kowalski@szkola.pl", "nagranie głosu, po którym da się rozpoznać osobę"],
    wyjasnienie: "Dane osobowe dotyczą osoby fizycznej, którą da się zidentyfikować — także służbowy e-mail z imieniem i nazwiskiem. Dane spółki (osoby prawnej) i zbiorcze statystyki nimi nie są.",
  },

  // ===================================================================== HTML I CSS (6: 3 teoria + 3 praktyka)
  {
    dzial: "html-css", podtemat: "html-struktura", typ: "pary",
    text: "Dopasuj znacznik semantyczny HTML5 do fragmentu strony, który powinien otaczać.",
    pary: [
      ["header", "nagłówek strony z logo i tytułem"],
      ["nav", "główne menu z odnośnikami"],
      ["main", "główna treść strony — jedna na stronie"],
      ["article", "samodzielny wpis na blogu z komentarzami"],
      ["aside", "panel boczny z reklamą"],
      ["footer", "stopka z danymi autora strony"],
    ],
    wyjasnienie: "Znaczniki semantyczne opisują rolę fragmentu: header — nagłówek, nav — nawigacja, main — główna treść, article — samodzielna całość, aside — treść poboczna, footer — stopka.",
  },
  {
    dzial: "html-css", podtemat: "css-selektory", typ: "zamkniete",
    text: "Jaki kolor będzie miał tekst akapitu, jeśli wszystkie poniższe reguły są w tym samym arkuszu?",
    kod: `<p id="info" class="tekst">Uwaga!</p>

p.tekst { color: orange; }
#info   { color: green; }
.tekst  { color: blue; }
p       { color: red; }`,
    opcje: ["zielony", "pomarańczowy", "niebieski", "czerwony"],
    poprawna: "zielony",
    wyjasnienie: "Wygrywa reguła o największej specyficzności, a nie ta zapisana najniżej: identyfikator (#info) jest silniejszy niż znacznik z klasą (p.tekst), sama klasa i sam znacznik.",
  },
  {
    dzial: "html-css", podtemat: "css-selektory", typ: "zamkniete",
    text: "Ile pikseli wynosi szerokość elementu liczona od lewej do prawej krawędzi ramki (bez box-sizing)?",
    kod: `div {
    width: 300px;
    padding: 20px;
    border: 5px solid black;
    margin: 10px;
}`,
    opcje: ["350 px", "370 px", "340 px", "325 px"],
    poprawna: "350 px",
    wyjasnienie: "Model pudełkowy: treść 300 + padding 2·20 + ramka 2·5 = 350 px. Margines (wtedy 370) leży poza ramką, a 340 i 325 to policzenie paddingu lub ramki tylko raz albo wcale.",
  },
  {
    dzial: "html-css", podtemat: "css-uklad", typ: "luki",
    text: "Blok z aktualnościami ma stałą wysokość 300 px. Uzupełnij regułę tak, aby przy zbyt długiej treści pojawiał się pasek przewijania — ale tylko wtedy, gdy jest potrzebny.",
    kod: `#aktualnosci {
    height: 300px;
    [[1]]: [[2]];
}`,
    odpowiedzi: [["overflow", "overflow-y"], ["auto"]],
    wyjasnienie: "overflow: auto pokazuje pasek tylko przy nadmiarze treści. scroll pokazuje go zawsze, hidden ucina treść, a visible (domyślne) pozwala jej wyjść poza blok.",
  },
  {
    dzial: "html-css", podtemat: "html-struktura", typ: "luki",
    text: "Uzupełnij kod tak, aby słowa „do piątku” zostały pogrubione semantycznie — jako tekst ważny, a nie tylko wizualnie.",
    kod: `<p>Prace oddajemy [[1]]do piątku[[2]].</p>`,
    odpowiedzi: [["<strong>"], ["</strong>"]],
    wyjasnienie: "strong oznacza ważny tekst (przeglądarka go pogrubia, czytnik ekranu akcentuje). Znacznik b tylko pogrubia — bez znaczenia, a em to akcent wyświetlany kursywą.",
  },
  {
    dzial: "html-css", podtemat: "css-rwd", typ: "luki",
    text: "Panele w bloku .kontener mają stać obok siebie, a na ekranach o szerokości do 600 px — jeden pod drugim. Uzupełnij kod.",
    kod: `.kontener {
    display: [[1]];
}

@media ([[2]]: 600px) {
    .kontener {
        flex-direction: [[3]];
    }
}`,
    odpowiedzi: [["flex"], ["max-width"], ["column"]],
    wyjasnienie: "display: flex ustawia dzieci w rzędzie, warunek max-width: 600px działa dla okien do 600 px, a flex-direction: column układa elementy w kolumnie (jeden pod drugim).",
  },

  // ===================================================================== MULTIMEDIA (5)
  {
    dzial: "multimedia", podtemat: "mm-osadzanie", typ: "luki",
    text: "Uzupełnij kod tak, aby film miał przyciski sterowania, a przeglądarka znała typ pliku.",
    kod: `<video [[1]] width="640">
  <source src="film.mp4" type="[[2]]">
  Twoja przeglądarka nie obsługuje wideo.
</video>`,
    odpowiedzi: [["controls"], ["video/mp4"]],
    wyjasnienie: "Atrybut controls pokazuje sterowanie odtwarzaczem; type to typ MIME pliku: video/mp4.",
  },
  {
    dzial: "multimedia", podtemat: "mm-formaty", typ: "zamkniete",
    text: "Który z formatów zapisu dźwięku stosuje kompresję stratną?",
    opcje: ["MP3", "FLAC", "WAV", "ALAC"],
    poprawna: "MP3",
    wyjasnienie: "MP3 usuwa część informacji (stratnie). FLAC i ALAC to kompresja bezstratna, a WAV to zwykle dźwięk nieskompresowany.",
  },
  {
    dzial: "multimedia", podtemat: "mm-osadzanie", typ: "wielokrotne",
    text: "Film w tle strony ma startować sam, bez kliknięcia. Które atrybuty elementu video są do tego potrzebne, żeby przeglądarka nie zablokowała odtwarzania?",
    opcje: ["autoplay", "muted", "controls", "preload=\"auto\"", "poster"],
    poprawne: ["autoplay", "muted"],
    wyjasnienie: "Przeglądarki pozwalają na autoodtwarzanie tylko wyciszonego filmu: autoplay + muted. preload mówi tylko, ile danych pobrać z wyprzedzeniem, poster to obrazek przed startem.",
  },
  {
    dzial: "multimedia", podtemat: "mm-barwy", typ: "zamkniete",
    text: "Jaki minimalny współczynnik kontrastu tekstu do tła wymaga WCAG (poziom AA) dla zwykłego tekstu?",
    opcje: ["4,5 : 1", "3 : 1", "7 : 1", "4 : 1"],
    poprawna: "4,5 : 1",
    wyjasnienie: "WCAG AA: 4,5:1 dla zwykłego tekstu, 3:1 tylko dla dużego. 7:1 to poziom AAA.",
  },
  {
    dzial: "multimedia", podtemat: "mm-animacje", typ: "pary",
    text: "Dopasuj element CSS do jego roli w animacji.",
    pary: [
      ["@keyframes", "definiuje kolejne stany animacji"],
      ["animation-duration", "czas trwania jednego cyklu"],
      ["animation-delay", "czas oczekiwania przed startem animacji"],
      ["animation-iteration-count", "liczba powtórzeń animacji"],
      ["transition", "płynne przejście przy zmianie wartości właściwości"],
    ],
    wyjasnienie: "@keyframes opisuje klatki, animation-duration — długość cyklu, animation-delay — opóźnienie startu, iteration-count — powtórzenia; transition animuje zmianę wartości (np. przy :hover).",
  },

  // ===================================================================== GRAFIKA (4)
  {
    dzial: "grafika", podtemat: "gfx-rozdzielczosc", typ: "zamkniete",
    text: "Zdjęcie ma wymiary 3000 × 2000 pikseli. Jaki będzie rozmiar wydruku w rozdzielczości 300 DPI?",
    opcje: ["10 × 6,67 cala", "10 × 6,67 cm", "12,5 × 8,33 cala", "25,4 × 16,93 cala"],
    poprawna: "10 × 6,67 cala",
    wyjasnienie: "DPI to punkty na CAL: 3000/300 = 10 cali, 2000/300 ≈ 6,67 cala (to ok. 25,4 × 16,9 cm). 12,5 × 8,33 cala wyszłoby przy 240 DPI.",
  },
  {
    dzial: "grafika", podtemat: "gfx-formaty", typ: "pary",
    text: "Dopasuj format pliku graficznego do jego najważniejszej cechy.",
    pary: [
      ["JPG", "kompresja stratna, bez przezroczystości"],
      ["PNG", "kompresja bezstratna i pełny kanał alfa"],
      ["GIF", "animacja i paleta najwyżej 256 kolorów"],
      ["SVG", "opis wektorowy zapisany w XML"],
    ],
    wyjasnienie: "JPG — zdjęcia (stratnie), PNG — bezstratnie z kanałem alfa, GIF — animacje z paletą 256 barw, SVG — grafika wektorowa (tekst XML).",
  },
  {
    dzial: "grafika", podtemat: "gfx-raster-wektor", typ: "wielokrotne",
    text: "Które cechy dotyczą grafiki wektorowej?",
    opcje: [
      "można ją powiększać bez utraty jakości",
      "obraz jest opisany obiektami: liniami, krzywymi, figurami",
      "dla prostego logo plik jest zwykle mniejszy niż bitmapa",
      "jakość zależy od rozdzielczości, w jakiej zapisano plik",
      "przy dużym powiększeniu widać schodkowanie krawędzi",
    ],
    poprawne: [
      "można ją powiększać bez utraty jakości",
      "obraz jest opisany obiektami: liniami, krzywymi, figurami",
      "dla prostego logo plik jest zwykle mniejszy niż bitmapa",
    ],
    wyjasnienie: "Wektor = opis matematyczny obiektów, rysowany od nowa w każdej skali. Zależność od rozdzielczości i „schodki” (pikseloza) to cechy grafiki rastrowej.",
  },
  {
    dzial: "grafika", podtemat: "gfx-zaznaczenia", typ: "zamkniete",
    text: "W GIMP-ie zamalowujesz fragment maski warstwy na czarno. Co stanie się z tym fragmentem warstwy?",
    opcje: [
      "zostanie ukryty, ale jego piksele pozostaną nienaruszone",
      "zostanie trwale usunięty z warstwy",
      "stanie się półprzezroczysty (krycie 50%)",
      "zostanie zamalowany na czarno na samej warstwie",
    ],
    poprawna: "zostanie ukryty, ale jego piksele pozostaną nienaruszone",
    wyjasnienie: "Na masce czarny ukrywa, biały odsłania, a szarości dają częściową przezroczystość. Maska nie niszczy pikseli — zamalowanie jej na biało przywróci fragment.",
  },

  // ===================================================================== CMS (4)
  {
    dzial: "cms", podtemat: "cms-instalacja", typ: "zamkniete",
    text: "W którym pliku WordPress przechowuje dane połączenia z bazą danych (nazwa bazy, użytkownik, hasło)?",
    opcje: ["wp-config.php", "wp-settings.php", "wp-load.php", "configuration.php"],
    poprawna: "wp-config.php",
    wyjasnienie: "WordPress: wp-config.php. wp-settings.php i wp-load.php to pliki rdzenia ładujące WordPressa, a configuration.php to odpowiednik w Joomli.",
  },
  {
    dzial: "cms", podtemat: "cms-tresci", typ: "pary",
    text: "Dopasuj rolę użytkownika WordPressa do jej uprawnień.",
    pary: [
      ["Administrator", "zarządza całą witryną, wtyczkami i użytkownikami"],
      ["Redaktor", "publikuje i edytuje także wpisy innych osób"],
      ["Autor", "publikuje i edytuje tylko własne wpisy"],
      ["Współpracownik", "pisze wpisy, ale nie może ich opublikować"],
      ["Subskrybent", "może tylko zarządzać swoim profilem"],
    ],
    wyjasnienie: "Role WordPressa mają rosnące uprawnienia: Subskrybent → Współpracownik → Autor → Redaktor → Administrator.",
  },
  {
    dzial: "cms", podtemat: "cms-aktualizacje", typ: "wielokrotne",
    text: "Co należy zrobić PRZED aktualizacją WordPressa i wtyczek na działającej stronie?",
    opcje: [
      "kopię zapasową plików strony (motywy, wtyczki, media)",
      "kopię zapasową bazy danych",
      "usunąć wp-config.php, żeby aktualizacja utworzyła go od nowa",
      "wyłączyć certyfikat SSL na czas aktualizacji",
    ],
    poprawne: ["kopię zapasową plików strony (motywy, wtyczki, media)", "kopię zapasową bazy danych"],
    wyjasnienie: "Pełna kopia to pliki i baza — dopiero wtedy da się cofnąć nieudaną aktualizację. Usunięcie wp-config.php zerwałoby połączenie z bazą, a SSL nie ma związku z aktualizacją.",
  },
  {
    dzial: "cms", podtemat: "cms-tresci", typ: "zamkniete",
    text: "Treść „O nas” ma być stale dostępna w menu, bez daty publikacji i kategorii. Jak ją dodać w WordPressie?",
    opcje: ["jako stronę", "jako wpis", "jako wpis przypięty na górze bloga", "jako stronę archiwum kategorii"],
    poprawna: "jako stronę",
    wyjasnienie: "Strony są statyczne i hierarchiczne. Wpisy — także przypięte — mają datę, kategorie i tagi, a archiwum kategorii to lista wpisów.",
  },

  // ===================================================================== ALGORYTMY (4)
  {
    dzial: "algorytmy", podtemat: "alg-liczbowe", typ: "luki",
    text: "Uzupełnij funkcję liczącą NWD algorytmem Euklidesa (wersja z resztą z dzielenia).",
    kod: `int nwd(int a, int b) {
    while (b != [[1]]) {
        int r = a [[2]] b;
        a = b;
        b = [[3]];
    }
    return a;
}`,
    odpowiedzi: [["0"], ["%"], ["r"]],
    wyjasnienie: "Dopóki b ≠ 0: r = a mod b, potem a ← b, b ← r. Wynikiem jest a.",
  },
  {
    dzial: "algorytmy", podtemat: "alg-sortowanie", typ: "otwarte",
    text: "Tablica ma postać [5, 1, 4, 2]. Jak wygląda po PIERWSZYM przebiegu sortowania bąbelkowego rosnąco? Wpisz liczby oddzielone przecinkami.",
    akceptowane: ["1, 4, 2, 5", "1,4,2,5", "[1, 4, 2, 5]", "1 4 2 5"],
    wyjasnienie: "Porównujemy sąsiadów: (5,1)→zamiana, (5,4)→zamiana, (5,2)→zamiana. Największy element „wypływa” na koniec: 1, 4, 2, 5.",
  },
  {
    dzial: "algorytmy", podtemat: "alg-schematy", typ: "pary",
    text: "Dopasuj kształt bloku w schemacie blokowym do jego znaczenia.",
    pary: [
      ["owal", "początek lub koniec algorytmu"],
      ["prostokąt", "operacja (np. przypisanie, obliczenie)"],
      ["romb", "warunek — decyzja tak/nie"],
      ["równoległobok", "wprowadzenie lub wyprowadzenie danych"],
    ],
    wyjasnienie: "Standardowe symbole schematów blokowych: owal (start/stop), prostokąt (operacja), romb (warunek), równoległobok (we/wy).",
  },
  {
    dzial: "algorytmy", podtemat: "alg-liczbowe", typ: "zamkniete",
    text: "Sprawdzając, czy liczba n jest pierwsza, do jakiej NAJMNIEJSZEJ wartości wystarczy szukać jej dzielników, żeby wynik był zawsze poprawny?",
    opcje: ["√n", "n / 2", "n − 1", "log₂ n"],
    poprawna: "√n",
    wyjasnienie: "Gdyby n = a·b i oba dzielniki były większe od √n, iloczyn przekroczyłby n — więc wystarczy √n. Granice n/2 i n−1 też dają dobry wynik, ale nie są najmniejsze; log₂ n jest za mała (np. dla 25).",
  },

  // ===================================================================== JAVASCRIPT (4: 2 teoria + 2 praktyka)
  {
    dzial: "javascript", podtemat: "js-podstawy", typ: "zamkniete",
    text: "Co wypisze ten fragment skryptu w konsoli?",
    kod: `console.log(5 == "5", 5 === "5");`,
    opcje: ["true false", "true true", "false false", "false true"],
    poprawna: "true false",
    wyjasnienie: "== porównuje po zamianie typów (napis \"5\" staje się liczbą 5), a === wymaga zgodności wartości i typu — liczba to nie napis.",
  },
  {
    dzial: "javascript", podtemat: "js-tablice-obiekty", typ: "zamkniete",
    text: "Co wypisze skrypt operujący na tablicy?",
    kod: `const oceny = [4, 5, 3];
oceny.push(6);
console.log(oceny.length, oceny[1]);`,
    opcje: ["4 5", "4 4", "3 5", "4 6"],
    poprawna: "4 5",
    wyjasnienie: "push dopisuje 6 na końcu, więc tablica ma 4 elementy. Indeksy liczy się od 0: oceny[1] to drugi element, czyli 5.",
  },
  {
    dzial: "javascript", podtemat: "js-dom", typ: "luki",
    text: "Uzupełnij skrypt: pobierz do zmiennej pole o id „imie”, odczytaj wpisany tekst i wypisz powitanie w akapicie o id „powitanie”.",
    kod: `const pole = document.[[1]]("imie");
const imie = pole.[[2]];
document.getElementById("powitanie").[[3]] = "Witaj, " + imie;`,
    odpowiedzi: [["getElementById"], ["value"], ["innerHTML", "textContent", "innerText"]],
    wyjasnienie: "getElementById(\"imie\") zwraca element (bez znaku #), wpisany tekst pola jest we właściwości value, a treść akapitu ustawia innerHTML (albo textContent).",
  },
  {
    dzial: "javascript", podtemat: "js-dom", typ: "luki",
    text: "Uzupełnij kod: kliknięcie przycisku ma uruchomić funkcję oblicz(), która doda liczby z dwóch pól i wypisze sumę w akapicie o id „wynik”.",
    kod: `<input type="number" id="a">
<input type="number" id="b">
<button [[1]]="[[2]]">Oblicz</button>
<p id="wynik"></p>

<script>
[[3]] oblicz() {
    const a = [[4]](document.getElementById("a").value);
    const b = Number(document.getElementById("b").value);
    document.getElementById("wynik").innerHTML = "Suma: " + (a + b);
}
</script>`,
    odpowiedzi: [["onclick"], ["oblicz()", "oblicz();"], ["function"], ["Number", "parseFloat", "parseInt", "Number.parseFloat", "Number.parseInt"]],
    wyjasnienie: "Atrybut onclick=\"oblicz()\" wywołuje funkcję po kliknięciu (bez nawiasów nic by się nie wykonało). Funkcję deklaruje słowo function. Wartość pola to napis — bez Number() dodawanie skleiłoby \"2\" i \"3\" w \"23\".",
  },

  // ===================================================================== C++ (4)
  {
    dzial: "cpp", podtemat: "cpp-operatory", typ: "zamkniete",
    text: "Co wypisze ten fragment programu z dzieleniem dwóch zmiennych int?",
    kod: `int a = 7, b = 2;
cout << a / b;`,
    opcje: ["3", "3.5", "4", "1"],
    poprawna: "3",
    wyjasnienie: "Obie zmienne są typu int, więc dzielenie jest całkowite — część ułamkowa jest odrzucana (nie zaokrąglana). 1 to reszta: a % b.",
  },
  {
    dzial: "cpp", podtemat: "cpp-petle", typ: "luki",
    text: "Uzupełnij program tak, aby wypisał sumę liczb od 1 do 10 (czyli 55).",
    kod: `#include <iostream>
using namespace std;

int main() {
    int suma = 0;
    for (int i = 1; i [[1]] 10; i++) {
        suma [[2]] i;
    }
    [[3]] << suma << endl;
    return 0;
}`,
    odpowiedzi: [["<="], ["+="], ["cout", "std::cout"]],
    wyjasnienie: "Pętla musi objąć 10 (<=), suma rośnie o i (+=), wynik wypisuje strumień cout.",
  },
  {
    dzial: "cpp", podtemat: "cpp-warunki", typ: "zamkniete",
    text: "Co wypisze program z instrukcją switch?",
    kod: `int x = 2;
switch (x) {
    case 1: cout << "A";
    case 2: cout << "B";
    case 3: cout << "C"; break;
    default: cout << "D";
}`,
    opcje: ["BC", "B", "BCD", "ABC"],
    poprawna: "BC",
    wyjasnienie: "Wykonanie zaczyna się od case 2 i — bez break — przechodzi do case 3, gdzie break kończy switch.",
  },
  {
    dzial: "cpp", podtemat: "cpp-funkcje", typ: "zamkniete",
    text: "Co wypisze program, w którym funkcja przyjmuje parametr przez referencję?",
    kod: `void podwoj(int &a) {
    a = a * 2;
}

int main() {
    int x = 5;
    podwoj(x);
    cout << x;
}`,
    opcje: ["10", "5", "20", "25"],
    poprawna: "10",
    wyjasnienie: "Parametr przekazany przez referencję (&) — funkcja zmienia oryginalną zmienną x. Bez & wypisałoby 5.",
  },

  // ===================================================================== SQL (10: 5 teoria + 5 praktyka)
  {
    dzial: "sql", podtemat: "sql-select", typ: "luki",
    text: "Uzupełnij zapytanie: 5 pierwszych nazwisk uczniów klasy 3a w kolejności alfabetycznej.",
    kod: `SELECT nazwisko
FROM uczniowie
[[1]] klasa = '3a'
[[2]] BY nazwisko
[[3]] 5;`,
    odpowiedzi: [["WHERE"], ["ORDER"], ["LIMIT"]],
    wyjasnienie: "WHERE filtruje wiersze, ORDER BY sortuje (domyślnie rosnąco), LIMIT ogranicza liczbę wyników.",
  },
  {
    dzial: "sql", podtemat: "sql-agregacja", typ: "luki",
    text: "Uzupełnij zapytanie: liczba uczniów w każdej klasie, ale tylko dla klas liczących ponad 20 osób.",
    kod: `SELECT klasa, [[1]](*) AS liczba
FROM uczniowie
[[2]] BY klasa
[[3]] COUNT(*) > 20;`,
    odpowiedzi: [["COUNT"], ["GROUP"], ["HAVING"]],
    wyjasnienie: "COUNT liczy wiersze w grupie, GROUP BY tworzy grupy, HAVING filtruje grupy (WHERE działa przed grupowaniem i nie zna COUNT).",
  },
  {
    dzial: "sql", podtemat: "sql-join", typ: "zamkniete",
    text: "Co zwróci złączenie uczniowie LEFT JOIN oceny ON uczniowie.id = oceny.uczen_id?",
    opcje: [
      "wszystkich uczniów; ci bez ocen dostaną NULL w kolumnach tabeli oceny",
      "tylko uczniów, którzy mają co najmniej jedną ocenę",
      "wszystkie oceny; oceny bez ucznia dostaną NULL w kolumnach tabeli uczniowie",
      "wszystkich uczniów, każdego w jednym wierszu, nawet jeśli ma kilka ocen",
    ],
    poprawna: "wszystkich uczniów; ci bez ocen dostaną NULL w kolumnach tabeli oceny",
    wyjasnienie: "LEFT JOIN zachowuje wszystkie wiersze lewej tabeli; brak dopasowania daje NULL. Uczeń z trzema ocenami pojawi się w trzech wierszach. Tylko dopasowane zwraca INNER JOIN, a „wszystkie oceny” — RIGHT JOIN.",
  },
  {
    dzial: "sql", podtemat: "sql-dml", typ: "wielokrotne",
    text: "Które polecenia należą do języka manipulacji danymi (DML)?",
    opcje: ["INSERT", "UPDATE", "DELETE", "CREATE TABLE", "ALTER TABLE", "DROP TABLE"],
    poprawne: ["INSERT", "UPDATE", "DELETE"],
    wyjasnienie: "DML zmienia dane w tabelach. CREATE, ALTER i DROP zmieniają strukturę — to DDL. Uwaga: DELETE (DML) usuwa wiersze, DROP (DDL) — całą tabelę.",
  },
  {
    dzial: "sql", podtemat: "sql-ddl", typ: "pary",
    text: "Dopasuj ograniczenie kolumny do jego znaczenia.",
    pary: [
      ["PRIMARY KEY", "jednoznacznie identyfikuje każdy wiersz tabeli"],
      ["FOREIGN KEY", "wskazuje klucz w innej tabeli (relacja)"],
      ["UNIQUE", "wartości nie mogą się powtarzać, ale dopuszcza NULL"],
      ["NOT NULL", "kolumna musi mieć wartość"],
      ["AUTO_INCREMENT", "automatycznie nadaje kolejne numery"],
    ],
    wyjasnienie: "Klucz główny = UNIQUE + NOT NULL dla identyfikatora; samo UNIQUE pilnuje niepowtarzalności, ale dopuszcza NULL. Klucz obcy pilnuje spójności relacji.",
  },
  {
    dzial: "sql", podtemat: "sql-ddl", typ: "luki",
    text: "Uzupełnij polecenia: utwórz tabelę książek powiązaną z tabelą autorzy, a potem dodaj do niej kolumnę rok_wydania.",
    kod: `CREATE [[1]] ksiazki (
  id INT PRIMARY KEY AUTO_INCREMENT,
  tytul VARCHAR(100) NOT NULL,
  autor_id INT,
  FOREIGN KEY (autor_id) [[2]] autorzy(id)
);

ALTER TABLE ksiazki [[3]] rok_wydania INT;`,
    odpowiedzi: [["TABLE"], ["REFERENCES"], ["ADD", "ADD COLUMN"]],
    wyjasnienie: "CREATE TABLE tworzy tabelę, klucz obcy wskazuje tabelę i kolumnę przez REFERENCES autorzy(id), a ALTER TABLE … ADD dokłada kolumnę do istniejącej tabeli.",
  },
  {
    dzial: "sql", podtemat: "sql-dml", typ: "luki",
    text: "Uzupełnij polecenie, które dopisze do tabeli uczniowie nową uczennicę: Ola Nowak z klasy 2a.",
    kod: `[[1]] INTO uczniowie (imie, nazwisko, klasa)
[[2]] ('Ola', 'Nowak', '2a');`,
    odpowiedzi: [["INSERT"], ["VALUES"]],
    wyjasnienie: "INSERT INTO tabela (kolumny) VALUES (wartości) — wartości w tej samej kolejności co kolumny, napisy w apostrofach.",
  },
  {
    dzial: "sql", podtemat: "sql-join", typ: "luki",
    text: "Uzupełnij zapytanie: nazwiska uczniów razem z ich ocenami (tylko uczniowie, którzy mają oceny), od najwyższej oceny.",
    kod: `SELECT uczniowie.nazwisko, oceny.ocena
FROM uczniowie
[[1]] oceny [[2]] uczniowie.id = oceny.uczen_id
ORDER BY oceny.ocena [[3]];`,
    odpowiedzi: [["JOIN", "INNER JOIN"], ["ON"], ["DESC"]],
    wyjasnienie: "JOIN (INNER JOIN) łączy tylko dopasowane wiersze, warunek złączenia stoi po ON, a DESC sortuje malejąco (domyślne ASC — rosnąco).",
  },
  {
    dzial: "sql", podtemat: "sql-projektowanie", typ: "zamkniete",
    text: "Uczeń może chodzić na wiele kółek zainteresowań, a na kółko chodzi wielu uczniów. Jak zapisać ten związek w relacyjnej bazie danych?",
    opcje: [
      "tabela pośrednicząca z kluczami obcymi do obu tabel",
      "klucz obcy do kółka w tabeli uczniów",
      "klucz obcy do ucznia w tabeli kółek",
      "kolumna z listą identyfikatorów kółek w tabeli uczniów",
    ],
    poprawna: "tabela pośrednicząca z kluczami obcymi do obu tabel",
    wyjasnienie: "Związek wiele-do-wielu rozbija się na dwa związki jeden-do-wielu przez tabelę łączącą (np. uczniowie_kolka). Jeden klucz obcy opisuje tylko jeden-do-wielu, a lista w kolumnie łamie 1NF.",
  },
  {
    dzial: "sql", podtemat: "sql-uprawnienia", typ: "zamkniete",
    text: "Co oznacza polecenie GRANT SELECT ON szkola.* TO 'jan'@'localhost'; ?",
    opcje: [
      "jan łączący się z localhost może czytać wszystkie tabele bazy szkola",
      "jan łączący się z dowolnego komputera może czytać wszystkie tabele bazy szkola",
      "jan łączący się z localhost może czytać i zmieniać wszystkie tabele bazy szkola",
      "jan łączący się z localhost może czytać wszystkie bazy danych na serwerze",
    ],
    poprawna: "jan łączący się z localhost może czytać wszystkie tabele bazy szkola",
    wyjasnienie: "SELECT = tylko odczyt, szkola.* = wszystkie tabele jednej bazy (*.* oznaczałoby wszystkie bazy), a @'localhost' ogranicza konto do połączeń z tego samego komputera.",
  },

  // ===================================================================== PHP (10: 7 praktyka + 3 teoria)
  {
    dzial: "php", podtemat: "php-skladnia", typ: "zamkniete",
    text: "Co wypisze skrypt PHP dodający napis i liczbę?",
    kod: `<?php
$a = "5";
$b = 3;
echo $a + $b;`,
    opcje: ["8", "53", "35", "błąd TypeError"],
    poprawna: "8",
    wyjasnienie: "Operator + w PHP działa na liczbach — napis \"5\" zostaje zamieniony na 5. Do łączenia napisów służy kropka: $a . $b dałoby 53.",
  },
  {
    dzial: "php", podtemat: "php-formularze", typ: "luki",
    text: "Formularz wysyła pole imie metodą POST. Uzupełnij skrypt, który bezpiecznie wypisze powitanie.",
    kod: `<?php
if (isset($_[[1]]['imie'])) {
    $imie = htmlspecialchars($_POST['imie']);
    [[2]] "Witaj, " [[3]] $imie;
}
?>`,
    odpowiedzi: [["POST"], ["echo", "print"], ["."]],
    wyjasnienie: "Dane z metody POST są w $_POST, wypisuje się je echo, a napisy łączy kropka.",
  },
  {
    dzial: "php", podtemat: "php-funkcje-tablice", typ: "pary",
    text: "Dopasuj funkcję PHP do tego, co robi.",
    pary: [
      ["count()", "zwraca liczbę elementów tablicy"],
      ["strlen()", "zwraca liczbę znaków (bajtów) napisu"],
      ["isset()", "sprawdza, czy zmienna istnieje i nie jest null"],
      ["empty()", "sprawdza, czy zmienna jest pusta (np. 0, \"\", null)"],
      ["explode()", "dzieli napis na tablicę według separatora"],
      ["implode()", "łączy elementy tablicy w jeden napis"],
    ],
    wyjasnienie: "explode i implode to para odwrotnych operacji: napis → tablica i tablica → napis. isset odpowiada „czy jest”, empty — „czy jest pusta”.",
  },
  {
    dzial: "php", podtemat: "php-mysqli", typ: "luki",
    text: "Uzupełnij skrypt, który łączy się z bazą, wypisuje imiona uczniów i zamyka połączenie.",
    kod: `<?php
$polaczenie = [[1]]("localhost", "root", "", "szkola");
$wynik = mysqli_query($polaczenie, "SELECT imie FROM uczniowie");
while ($wiersz = [[2]]($wynik)) {
    echo $wiersz['imie'] . "<br>";
}
[[3]]($polaczenie);
?>`,
    odpowiedzi: [["mysqli_connect"], ["mysqli_fetch_assoc", "mysqli_fetch_array"], ["mysqli_close"]],
    wyjasnienie: "mysqli_connect otwiera połączenie, mysqli_fetch_assoc pobiera kolejny wiersz jako tablicę asocjacyjną, mysqli_close je zamyka.",
  },
  {
    dzial: "php", podtemat: "php-sesje", typ: "wielokrotne",
    text: "Które zdania o sesjach i ciasteczkach w PHP są prawdziwe?",
    opcje: [
      "session_start() wywołuje się przed wysłaniem treści do przeglądarki",
      "dane zapisane w $_SESSION są przechowywane na serwerze",
      "ciasteczko z setcookie() jest przechowywane w przeglądarce",
      "z $_SESSION można korzystać bez wywołania session_start()",
      "ciasteczko z setcookie() jest w $_COOKIE już w tym samym wywołaniu skryptu",
    ],
    poprawne: [
      "session_start() wywołuje się przed wysłaniem treści do przeglądarki",
      "dane zapisane w $_SESSION są przechowywane na serwerze",
      "ciasteczko z setcookie() jest przechowywane w przeglądarce",
    ],
    wyjasnienie: "Sesja = dane na serwerze + identyfikator w ciasteczku; bez session_start() tablica $_SESSION jest pusta. setcookie() tylko wysyła nagłówek — w $_COOKIE ciasteczko pojawi się dopiero przy następnym żądaniu.",
  },
  {
    dzial: "php", podtemat: "php-funkcje-tablice", typ: "zamkniete",
    text: "Co wypisze pętla foreach po tablicy asocjacyjnej?",
    kod: `<?php
$oceny = ["Ala" => 5, "Ola" => 4];
foreach ($oceny as $imie => $ocena) {
    echo $imie;
}`,
    opcje: ["AlaOla", "54", "Ala5Ola4", "01"],
    poprawna: "AlaOla",
    wyjasnienie: "W foreach ($tablica as $klucz => $wartosc) zmienna $imie dostaje klucze tablicy asocjacyjnej, a $ocena — wartości.",
  },
  {
    dzial: "php", podtemat: "php-pliki", typ: "otwarte",
    text: "W której superglobalnej tablicy PHP znajdują się informacje o plikach przesłanych formularzem (enctype=\"multipart/form-data\")? Wpisz jej nazwę.",
    akceptowane: ["$_FILES", "_FILES", "$_FILES[]"],
    wyjasnienie: "$_FILES zawiera nazwę, typ, rozmiar, ścieżkę tymczasową i kod błędu przesłanego pliku.",
  },
  {
    dzial: "php", podtemat: "php-sesje", typ: "zamkniete",
    text: "Jak długo będzie ważne ciasteczko ustawione tym poleceniem?",
    kod: `<?php
setcookie("motyw", "ciemny", time() + 3600);`,
    opcje: ["godzinę", "minutę", "dobę", "do zamknięcia przeglądarki"],
    poprawna: "godzinę",
    wyjasnienie: "Trzeci argument to moment wygaśnięcia w sekundach: time() + 3600 s = za godzinę. Bez tego argumentu ciasteczko znika po zamknięciu przeglądarki, a doba to 86400 s.",
  },
  {
    dzial: "php", podtemat: "php-sesje", typ: "zamkniete",
    text: "Użytkownik klika „Wyloguj”. Która funkcja niszczy całą jego sesję na serwerze?",
    opcje: ["session_destroy()", "session_unset()", "session_abort()", "session_reset()"],
    poprawna: "session_destroy()",
    wyjasnienie: "session_destroy() usuwa sesję z serwera. session_unset() tylko czyści zmienne w $_SESSION (sesja dalej istnieje), session_abort() porzuca niezapisane zmiany, a session_reset() przywraca ich wcześniejsze wartości.",
  },
  {
    dzial: "php", podtemat: "php-formularze", typ: "pary",
    text: "Dopasuj tablicę superglobalną PHP do danych, które zawiera.",
    pary: [
      ["$_GET", "parametry przekazane w adresie URL po znaku ?"],
      ["$_POST", "pola formularza wysłanego w treści żądania"],
      ["$_SESSION", "dane zapamiętane dla użytkownika między podstronami, np. login"],
      ["$_COOKIE", "wartości ciasteczek dołączone do żądania"],
      ["$_SERVER", "informacje o żądaniu i serwerze, np. adres IP klienta"],
    ],
    wyjasnienie: "$_GET — dane z adresu, $_POST — z treści żądania (formularz), $_SESSION — dane sesji (po session_start()), $_COOKIE — ciasteczka, $_SERVER — m.in. REMOTE_ADDR, REQUEST_METHOD.",
  },

  // ===================================================================== BEZPIECZEŃSTWO (4)
  {
    dzial: "bezpieczenstwo", podtemat: "sec-sqli", typ: "zamkniete",
    text: "W polu logowania ktoś wpisuje: ' OR '1'='1 i loguje się bez hasła. Na jaką podatność trafił?",
    opcje: ["SQL injection", "XSS", "CSRF", "brute force"],
    poprawna: "SQL injection",
    wyjasnienie: "Wpisany tekst zmienił treść zapytania SQL (warunek zawsze prawdziwy) — dane doklejono do zapytania zamiast przekazać jako parametr. XSS wstrzykuje skrypt do strony, CSRF wykonuje akcję w imieniu zalogowanego.",
  },
  {
    dzial: "bezpieczenstwo", podtemat: "sec-sqli", typ: "luki",
    text: "Uzupełnij zapytanie przygotowane (prepared statement), które chroni przed SQL injection.",
    kod: `<?php
$stmt = mysqli_prepare($conn, "SELECT * FROM uzytkownicy WHERE login = [[1]]");
mysqli_stmt_bind_param($stmt, "[[2]]", $login);
mysqli_stmt_execute($stmt);
?>`,
    odpowiedzi: [["?"], ["s"]],
    wyjasnienie: "Znak ? to miejsce na parametr; \"s\" oznacza, że parametr jest napisem (i — liczba całkowita, d — zmiennoprzecinkowa).",
  },
  {
    dzial: "bezpieczenstwo", podtemat: "sec-hasla", typ: "wielokrotne",
    text: "Które funkcje PHP są właściwe do bezpiecznego zapisu i sprawdzania haseł użytkowników?",
    opcje: ["password_hash()", "password_verify()", "md5()", "hash('sha256', ...)", "base64_encode()"],
    poprawne: ["password_hash()", "password_verify()"],
    wyjasnienie: "password_hash tworzy skrót z solą (bcrypt/Argon2), password_verify go sprawdza. MD5 i SHA-256 są za szybkie i bez soli, a base64 to tylko kodowanie — da się je odwrócić.",
  },
  {
    dzial: "bezpieczenstwo", podtemat: "sec-xss", typ: "zamkniete",
    text: "Komentarz użytkownika jest wypisywany na stronie. Której funkcji PHP użyć, aby wpisany kod <script> nie wykonał się w przeglądarce innych osób?",
    opcje: ["htmlspecialchars()", "addslashes()", "mysqli_real_escape_string()", "trim()"],
    poprawna: "htmlspecialchars()",
    wyjasnienie: "htmlspecialchars zamienia < > & \" na encje, więc przeglądarka wyświetli kod jako tekst — to ochrona przed XSS. addslashes i mysqli_real_escape_string zabezpieczają napis dla SQL, nie dla HTML.",
  },
];

// ----------------------------------------------------------------------------- sprawdzanie

const TYPY = {
  zamkniete: "ABCD (jedna odpowiedź)",
  wielokrotne: "checkboxy (kilka odpowiedzi)",
  luki: "uzupełnianie kodu",
  pary: "przeciąganie par (drag & drop)",
  otwarte: "krótka odpowiedź",
};

export function sprawdz(pytania, katalogTeorii) {
  const bledy = [];
  const teksty = new Set();
  const dl = (s, min, max) => typeof s === "string" && s.trim().length >= min && [...s].length <= max;
  pytania.forEach((q, i) => {
    const nr = `#${i + 1}`;
    if (!DZIALY[q.dzial]) bledy.push(`${nr}: nieznany dział ${q.dzial}`);
    if (katalogTeorii && !existsSync(join(katalogTeorii, q.dzial, `${q.podtemat}.md`)))
      bledy.push(`${nr}: podtemat ${q.dzial}/${q.podtemat} nie ma pliku z teorią`);
    if (!TYPY[q.typ]) bledy.push(`${nr}: nieznany typ ${q.typ}`);
    if (!dl(q.text, 1, 500)) bledy.push(`${nr}: treść 1–500 znaków`);
    if (teksty.has(q.text)) bledy.push(`${nr}: powtórzona treść`);
    teksty.add(q.text);
    if (!dl(q.wyjasnienie, 1, 600)) bledy.push(`${nr}: wyjaśnienie 1–600 znaków`);
    if (q.kod !== undefined && !dl(q.kod, 1, 2000)) bledy.push(`${nr}: kod 1–2000 znaków`);
    if (q.kod !== undefined && !["zamkniete", "luki"].includes(q.typ)) bledy.push(`${nr}: kod tylko przy ABCD i lukach`);

    if (q.typ === "zamkniete") {
      if (q.opcje?.length !== 4) bledy.push(`${nr}: pytanie ABCD musi mieć 4 opcje`);
      if (new Set(q.opcje).size !== q.opcje?.length) bledy.push(`${nr}: powtórzone opcje`);
      if (!q.opcje?.includes(q.poprawna)) bledy.push(`${nr}: poprawna spoza opcji`);
      if (!q.opcje?.every((o) => dl(o, 1, 200))) bledy.push(`${nr}: opcja 1–200 znaków`);
      // poprawna nie może się wyróżniać długością — to podpowiedź bez wiedzy
      const dlugosci = (q.opcje ?? []).map((o) => o.length);
      if (q.poprawna && q.poprawna.length > 1.6 * Math.max(...dlugosci.filter((d) => d !== q.poprawna.length), 1) && q.poprawna.length > 20)
        bledy.push(`${nr}: poprawna odpowiedź wyraźnie dłuższa od pozostałych`);
    }
    if (q.typ === "wielokrotne") {
      if (new Set(q.opcje).size !== q.opcje?.length) bledy.push(`${nr}: powtórzone opcje`);
      if (!q.opcje?.every((o) => dl(o, 1, 200))) bledy.push(`${nr}: opcja 1–200 znaków`);
      if (!q.poprawne?.every((p) => q.opcje.includes(p))) bledy.push(`${nr}: poprawna spoza opcji`);
      if (!(q.poprawne?.length >= 1 && q.poprawne.length <= q.opcje.length - 1))
        bledy.push(`${nr}: poprawnych musi być od 1 do n−1 (platforma odrzuca „wszystkie”)`);
    }
    if (q.typ === "luki") {
      const markery = [...(q.kod ?? "").matchAll(/\[\[(\d+)\]\]/g)].map((m) => Number(m[1]));
      const oczekiwane = markery.map((_, k) => k + 1);
      if (markery.join() !== oczekiwane.join()) bledy.push(`${nr}: markery luk muszą iść po kolei od [[1]], każdy raz`);
      if (markery.length < 1 || markery.length > 10) bledy.push(`${nr}: od 1 do 10 luk`);
      if (q.odpowiedzi?.length !== markery.length) bledy.push(`${nr}: liczba odpowiedzi ≠ liczba luk`);
      if (!q.odpowiedzi?.every((w) => w.length >= 1 && w.length <= 5 && w.every((x) => dl(x, 1, 100))))
        bledy.push(`${nr}: od 1 do 5 wariantów na lukę, każdy 1–100 znaków`);
    }
    if (q.typ === "pary") {
      if (!(q.pary?.length >= 3 && q.pary.length <= 10)) bledy.push(`${nr}: od 3 do 10 par`);
      if (new Set(q.pary.map(([l]) => l)).size !== q.pary.length) bledy.push(`${nr}: powtórzona lewa strona`);
      if (new Set(q.pary.map(([, p]) => p)).size !== q.pary.length) bledy.push(`${nr}: powtórzona prawa strona`);
      if (!q.pary.every(([l, p]) => dl(l, 1, 150) && dl(p, 1, 150))) bledy.push(`${nr}: element pary 1–150 znaków`);
    }
    if (q.typ === "otwarte") {
      if (!(q.akceptowane?.length >= 1 && q.akceptowane.length <= 10)) bledy.push(`${nr}: od 1 do 10 akceptowanych odpowiedzi`);
      if (!q.akceptowane?.every((a) => dl(a, 1, 200))) bledy.push(`${nr}: odpowiedź 1–200 znaków`);
    }
  });
  return bledy;
}

// ----------------------------------------------------------------------------- budowa testu

/** Deterministyczny generator pseudolosowy (mulberry32) — ten sam plik za każdym razem. */
function los(ziarno) {
  let a = ziarno;
  return () => {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function przetasuj(tab, rnd) {
  const a = [...tab];
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(rnd() * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
}

/**
 * Pytania w kształcie platformy (types/db.ts) + klucz + metadane (dział, podtemat, wyjaśnienie).
 * Kolejność opcji jest losowana ze stałym ziarnem, a pozycje poprawnych odpowiedzi w pytaniach ABCD
 * rozkładają się równo (pula wyrównana i przetasowana — jak w scripts/testy/generator.mjs).
 */
export function zbudujTest(pytania = PYTANIA, ziarno = 3032026) {
  const rnd = los(ziarno);
  const zamkniete = pytania.filter((q) => q.typ === "zamkniete");
  const pula = przetasuj(zamkniete.map((_, i) => i % 4), rnd);
  let nr = 0;
  const questions = [];
  const keys = [];
  const meta = [];
  for (const q of pytania) {
    if (q.typ === "zamkniete") {
      const zle = przetasuj(q.opcje.filter((o) => o !== q.poprawna), rnd);
      const opcje = [...zle];
      opcje.splice(pula[nr++], 0, q.poprawna);
      questions.push({ type: "closed", text: q.text, ...(q.kod ? { code: q.kod } : {}), options: opcje });
      keys.push([q.poprawna]);
    } else if (q.typ === "wielokrotne") {
      questions.push({ type: "multi", text: q.text, options: przetasuj(q.opcje, rnd) });
      keys.push([...q.poprawne]);
    } else if (q.typ === "otwarte") {
      questions.push({ type: "input", text: q.text });
      keys.push([...q.akceptowane]);
    } else if (q.typ === "luki") {
      questions.push({ type: "gaps", text: q.text, code: q.kod });
      keys.push(q.odpowiedzi.map((w) => [...w]));
    } else if (q.typ === "pary") {
      const lewa = q.pary.map(([l]) => l);
      const klucz = q.pary.map(([, p]) => p);
      const prawa = przetasuj(klucz, rnd);
      if (prawa.join("|") === klucz.join("|")) prawa.push(prawa.shift()); // nie zdradzaj kolejności
      questions.push({ type: "matching", text: q.text, left: lewa, right: prawa });
      keys.push(klucz);
    } else {
      throw new Error("nieznany typ: " + q.typ);
    }
    meta.push({ dzial: q.dzial, podtemat: q.podtemat, wyjasnienie: q.wyjasnienie });
  }
  const sections = Object.entries(DZIALY)
    .filter(([id]) => pytania.some((q) => q.dzial === id))
    .map(([id, title]) => ({ id, title }));
  return { questions, keys, meta, sections };
}

/** Dolar-cytat bez ryzyka kolizji: PHP w pytaniach ma `$`, ale nie ma znacznika `$diag$`. */
function dolar(json) {
  if (json.includes("$diag$")) throw new Error("treść zawiera znacznik $diag$");
  return `$diag$${json}$diag$::jsonb`;
}

const tablica = (tab) => "[\n" + tab.map((x) => "  " + JSON.stringify(x)).join(",\n") + "\n]";

export function doSql(pytania = PYTANIA) {
  const { questions, keys, meta, sections } = zbudujTest(pytania);
  return `-- generuj: node scripts/testy/diagnostyczny-inf03.mjs
-- ${PLIK_SQL} — treść testu diagnostycznego INF.03 (zakładka Teoria). Wymaga migracji 048.
-- PLIK GENEROWANY: pytania poprawiasz w scripts/testy/diagnostyczny-inf03.mjs i uruchamiasz skrypt ponownie.
-- ${questions.length} pytań; kolejność opcji wylosowana ze stałym ziarnem. Ponowne wgranie nadpisuje treść testu,
-- a stare podejścia zostają (mają własne rozbicie na działy policzone przy oddaniu).

insert into public.diagnostic_tests (id, qualification, title, sections, questions, keys, meta)
values (
  '${ID_TESTU}',
  'inf03',
  '${TYTUL}',
  ${dolar(tablica(sections))},
  ${dolar(tablica(questions))},
  ${dolar(tablica(keys))},
  ${dolar(tablica(meta))}
)
on conflict (id) do update set
  qualification = excluded.qualification,
  title = excluded.title,
  sections = excluded.sections,
  questions = excluded.questions,
  keys = excluded.keys,
  meta = excluded.meta,
  updated_at = now();
`;
}

// ----------------------------------------------------------------------------- dokument do przeglądu

const policz = (tab, klucz) => tab.reduce((m, q) => ({ ...m, [q[klucz]]: (m[q[klucz]] ?? 0) + 1 }), {});

export function doMarkdown(pytania) {
  const poDziale = policz(pytania, "dzial");
  const poTypie = policz(pytania, "typ");
  const out = [];
  out.push("# Test diagnostyczny INF.03 — pytania z odpowiedziami");
  out.push("");
  out.push(
    `${pytania.length} pytań opartych na teorii podpiętej do podtematów INF.03. Przy każdym pytaniu: dział, podtemat ` +
      "(z którego pliku teorii pochodzi), typ, poprawna odpowiedź ✅ i wyjaśnienie — uczeń widzi je po oddaniu testu.",
  );
  out.push("");
  out.push("> Plik generowany z `scripts/testy/diagnostyczny-inf03.mjs` — poprawki wprowadzaj tam i uruchom skrypt ponownie.");
  out.push(
    "> W tym podglądzie poprawna odpowiedź stoi na pozycji A. W teście (`supabase/" + PLIK_SQL + "`) kolejność opcji " +
      "jest wylosowana, a poprawne rozkładają się równo między A–D.",
  );
  out.push(
    "> Błędne odpowiedzi są celowo bliskie poprawnej (typowe pomyłki, sąsiednie pojęcia), ale tylko jedna odpowiedź jest prawdziwa.",
  );
  out.push("");
  out.push("## Rozkład");
  out.push("");
  out.push("| Dział | Pytań |");
  out.push("|---|---|");
  for (const [d, n] of Object.entries(poDziale)) out.push(`| ${DZIALY[d]} | ${n} |`);
  out.push("");
  out.push("| Typ pytania | Pytań |");
  out.push("|---|---|");
  for (const [t, n] of Object.entries(poTypie)) out.push(`| ${TYPY[t]} | ${n} |`);
  out.push("");
  out.push(
    "Działy INF.03 **bez notatek z teorią** (na razie tylko linki): BHP, Administracja serwerem WWW, " +
      "Dokumentacja i wdrożenie, Język angielski zawodowy — nie mają pytań w tej wersji.",
  );

  let nr = 0;
  for (const dzial of Object.keys(DZIALY)) {
    const grupa = pytania.filter((q) => q.dzial === dzial);
    if (grupa.length === 0) continue;
    out.push("");
    out.push(`## ${DZIALY[dzial]} (${grupa.length})`);
    for (const q of grupa) {
      nr++;
      out.push("");
      out.push(`### ${nr}. ${q.text}`);
      out.push("");
      out.push(`*${TYPY[q.typ]} · podtemat \`${q.podtemat}\`*`);
      out.push("");
      if (q.kod && q.typ !== "luki") out.push("```", q.kod, "```", "");
      if (q.typ === "zamkniete") {
        q.opcje.forEach((o, i) => out.push(`- **${"ABCD"[i]}.** ${o === q.poprawna ? "✅ " : ""}${o}`));
      } else if (q.typ === "wielokrotne") {
        for (const o of q.opcje) out.push(`- ${q.poprawne.includes(o) ? "✅" : "⬜"} ${o}`);
      } else if (q.typ === "luki") {
        out.push("```", q.kod, "```", "");
        q.odpowiedzi.forEach((w, i) => out.push(`- luka [[${i + 1}]]: ✅ ${w.map((x) => `\`${x}\``).join(" lub ")}`));
      } else if (q.typ === "pary") {
        out.push("| Lewa kolumna | Prawa kolumna (do przeciągnięcia) |");
        out.push("|---|---|");
        for (const [l, p] of q.pary) out.push(`| ${l} | ${p} |`);
      } else if (q.typ === "otwarte") {
        out.push(`✅ Akceptowane: ${q.akceptowane.map((a) => `\`${a}\``).join(", ")}`);
      }
      out.push("");
      out.push(`> ${q.wyjasnienie}`);
    }
  }
  out.push("");
  return out.join("\n");
}

// ----------------------------------------------------------------------------- uruchomienie

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const tu = dirname(fileURLToPath(import.meta.url));
  const repo = join(tu, "..", "..");
  const bledy = sprawdz(PYTANIA, join(repo, "scripts", "teoria"));
  if (bledy.length > 0) {
    console.error("Błędy w pytaniach:\n  " + bledy.join("\n  "));
    process.exit(1);
  }
  mkdirSync(join(repo, "docs"), { recursive: true });
  writeFileSync(join(repo, "docs", "test-diagnostyczny-inf03.md"), doMarkdown(PYTANIA));
  writeFileSync(join(repo, "supabase", PLIK_SQL), doSql(PYTANIA));
  const { keys, questions } = zbudujTest(PYTANIA);
  const pozycje = questions
    .map((q, i) => (q.type === "closed" ? "ABCD"[q.options.indexOf(keys[i][0])] : null))
    .filter(Boolean);
  console.log(
    `OK: ${PYTANIA.length} pytań | działy ${JSON.stringify(policz(PYTANIA, "dzial"))} | typy ${JSON.stringify(policz(PYTANIA, "typ"))}`,
  );
  console.log(`Pozycje poprawnych w ABCD: ${JSON.stringify(policz(pozycje.map((p) => ({ p })), "p"))}`);
  console.log(`Zapisano docs/test-diagnostyczny-inf03.md i supabase/${PLIK_SQL}`);
}
