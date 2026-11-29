**W skrócie:** część pisemna egzaminu zawodowego z kwalifikacji INF.04 to **test komputerowy**: **40 zadań zamkniętych** (jednokrotnego wyboru — cztery odpowiedzi, jedna poprawna), **60 minut**. Aby ją zdać, trzeba uzyskać **co najmniej 50% punktów**, czyli minimum **20 poprawnych odpowiedzi**. Pytania obejmują efekty kształcenia ze wszystkich jednostek kwalifikacji — od BHP, przez projektowanie i programowanie obiektowe, aplikacje desktopowe, mobilne i webowe, po testowanie, język angielski zawodowy i pracę zespołową. Najwięcej pytań dotyczy jednostek związanych z programowaniem i projektowaniem.

## Organizacja

| Element | Część pisemna |
|---|---|
| forma | test **elektroniczny** na komputerze (w systemie egzaminacyjnym), zadania losowane z banku |
| liczba zadań | **40** |
| rodzaj zadań | zamknięte, **jednokrotnego wyboru** (A, B, C, D) |
| czas | **60 minut** |
| próg zaliczenia | **50%** — co najmniej 20 punktów |
| punktacja | 1 pkt za poprawną odpowiedź, brak punktów ujemnych |

Wynik części pisemnej podaje się w procentach; razem z częścią praktyczną (próg **75%**) decyduje o uzyskaniu **certyfikatu kwalifikacji**. Każdą część można powtarzać niezależnie.

**Brak punktów ujemnych** → **zawsze zaznacz odpowiedź**, nawet zgadując.

## Zakres — jednostki efektów INF.04

| Jednostka | Zakres | Przykładowe tematy pytań |
|---|---|---|
| **INF.04.1** BHP | ergonomia, przepisy, pierwsza pomoc | odległość od monitora, przerwy, gaśnica do urządzeń elektrycznych, RKO |
| **INF.04.2** Podstawy informatyki | systemy liczbowe, kodowanie, sieci | zamiana BIN/HEX, kolor `#RRGGBB`, ASCII/UTF-8, porty, HTTP |
| **INF.04.3** Projektowanie oprogramowania | struktury danych, algorytmy, złożoność, cykl życia, wzorce, prawo | stos/kolejka, sortowania, Big O, model kaskadowy/spiralny, licencje |
| **INF.04.4** Programowanie obiektowe | klasy, dostęp, dziedziczenie, polimorfizm, wyjątki | wynik fragmentu kodu, modyfikatory, konstruktory, metody wirtualne |
| **INF.04.5** Aplikacje desktopowe | kontrolki, zdarzenia, okna | okno modalne, zdarzenie klawiatury, właściwości kontrolek |
| **INF.04.6** Aplikacje mobilne | XAML, layouty, binding, platformy | Entry/Switch/Slider, Grid/StackLayout, OnPlatform |
| **INF.04.7** Aplikacje webowe | React/Angular, asynchroniczność, JSON | useState, props, port 3000/4200, Promise, `fetch` |
| **INF.04.8** Testowanie i dokumentowanie | debugowanie, testy jednostkowe, dokumentacja | F9/F10/F11, `expect(...).toBe`, `[Fact]`, rodzaje testów |
| **INF.04.9** Język obcy zawodowy | dokumentacja, nazwy algorytmów | znaczenie fragmentu dokumentacji, *binary search* |
| **INF.04.10** Kompetencje personalne i społeczne | komunikacja, klient | parafraza, aktywne słuchanie |
| **INF.04.11** Organizacja pracy zespołu | Git, Scrum, planowanie | daily, backlog, commit, gałęzie |

Dokładny rozkład pytań między jednostki i przykładowe testy publikuje **CKE** (informator o egzaminie, arkusze z poprzednich sesji) — warto sprawdzić aktualną wersję przed egzaminem.

## Typy pytań, na które trzeba być gotowym

1. **„Co wypisze kod?”** — fragment w C#, C++, Javie lub JavaScripcie; trzeba prześledzić pętlę, rekurencję, przekazywanie parametrów, dzielenie całkowite, indeksy od 0.
2. **Uzupełnij kod** — która instrukcja da oczekiwany wynik.
3. **Znajdź błąd** — dlaczego kod nie działa (brak `break`, `=` zamiast `==`, wyjście poza tablicę).
4. **Definicje i pojęcia** — hermetyzacja, polimorfizm, iterator, LIFO, wzorzec fasady.
5. **Obliczenia** — zamiana systemów liczbowych, złożoność, kolory HEX.
6. **Narzędzia** — skróty debuggera, polecenia npm/dotnet/git, porty serwerów deweloperskich.
7. **Angielski** — tłumaczenie fragmentu dokumentacji lub komunikatu błędu.
8. **Sytuacje zawodowe** — rozmowa z klientem, rola w Scrumie, BHP.

### Przykład — śledzenie kodu

```csharp
int s = 0;
for (int i = 1; i <= 10; i += 3)
    s += i;
Console.Write(s);
```

`i` = 1, 4, 7, 10 → suma **22**. Pułapki: krok pętli, warunek `<=`, wartość końcowa.

### Przykład — rekurencja

```csharp
int F(int n) => n <= 1 ? 1 : n + F(n - 2);
Console.Write(F(7));
```

F(7) = 7 + F(5) = 7 + 5 + F(3) = 7 + 5 + 3 + F(1) = 7 + 5 + 3 + 1 = **16**.

## Strategia rozwiązywania

1. **Najpierw pytania łatwe** — szybko zbierz pewne punkty; trudne oznacz i wróć do nich.
2. Czas: 60 minut na 40 pytań = **1,5 minuty na pytanie** — nie utknij na jednym.
3. **Czytaj dokładnie** — słowa „NIE”, „błędnie”, „najlepiej”, „wyłącznie”, „wszystkie”.
4. Przy kodzie **zapisz na kartce** wartości zmiennych w kolejnych krokach.
5. **Eliminuj** odpowiedzi na pewno błędne — przy dwóch pozostałych szansa trafienia rośnie do 50%.
6. Pierwsza intuicja zwykle jest dobra — zmieniaj odpowiedź tylko z konkretnego powodu.
7. Na końcu **sprawdź, czy wszystkie pytania mają odpowiedź**.

## Jak się przygotować

- **Arkusze i testy z poprzednich lat** (strona CKE, serwisy z testami online) — rozwiązuj na czas, analizuj błędy.
- **Notatki z działów** tej mapy — sekcje „Na egzaminie” i „Sprawdź się”.
- Pisz i uruchamiaj krótkie programy — „co wypisze kod” najłatwiej zrozumieć, sprawdzając w praktyce.
- Powtarzaj **pojęcia teoretyczne** (filary OOP, modele cyklu życia, rodzaje testów, Scrum) i **liczby** (porty, progi BHP, złożoności).
- Ucz się w krótkich sesjach regularnie zamiast jednej długiej przed egzaminem; wysypiaj się.

## Na egzaminie

- **40 pytań, 60 minut, próg 50% (20 pkt)**; brak punktów ujemnych — zaznacz każdą odpowiedź.
- Zakres: wszystkie jednostki INF.04.1–INF.04.11, z przewagą programowania i projektowania.
- Do zdania kwalifikacji potrzebna też część praktyczna (próg 75%).
- Śledź kod na kartce; czytaj uważnie zaprzeczenia w treści.

## Sprawdź się

1. Ile pytań i ile czasu ma część pisemna INF.04 i ile trzeba odpowiedzieć poprawnie, by zdać?
2. Czy w teście są punkty ujemne za błędne odpowiedzi i co z tego wynika?
3. Co wypisze `int x = 17; Console.Write(x / 5 + x % 5);`?
4. Ile średnio czasu masz na jedno pytanie?
5. Jaki próg trzeba osiągnąć w części praktycznej, by uzyskać certyfikat kwalifikacji?

**Odpowiedzi:** 1. 40 pytań, 60 minut, co najmniej 20 poprawnych odpowiedzi (50%). 2. Nie — dlatego warto zaznaczyć odpowiedź w każdym pytaniu, nawet zgadując. 3. 5 (17 / 5 = 3, 17 % 5 = 2). 4. Ok. 1,5 minuty. 5. Co najmniej 75%.
