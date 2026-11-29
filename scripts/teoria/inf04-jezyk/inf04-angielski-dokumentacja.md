**W skrócie:** dokumentacja języków, bibliotek i narzędzi (Microsoft Learn, MDN, React, Node.js, Stack Overflow, GitHub) jest przede wszystkim **po angielsku**, a komunikaty błędów kompilatorów i środowisk często również. Programista musi umieć **szybko znaleźć** potrzebną informację (sygnatura metody, parametry, wartość zwracana, wyjątki, przykład), **zrozumieć komunikat błędu** i **zadać pytanie** lub zgłosić problem po angielsku. Na egzaminie INF.04 sprawdzana jest m.in. znajomość angielskiej terminologii i rozumienie fragmentów dokumentacji.

## Budowa typowej strony dokumentacji

Przykład — opis metody na Microsoft Learn (`String.Substring`):

| Sekcja | Co zawiera |
|---|---|
| **Namespace / Assembly** | przestrzeń nazw i biblioteka (`System`, `System.Runtime.dll`) |
| **Definition / Summary** | jednozdaniowy opis: *Retrieves a substring from this instance.* |
| **Overloads** | wersje przeciążone (różne zestawy parametrów) |
| **Parameters** | `startIndex Int32` — *The zero-based starting character position of a substring in this instance.* |
| **Returns** | wartość zwracana: *A string that is equivalent to the substring of length `length` that begins at `startIndex`…* |
| **Exceptions** | `ArgumentOutOfRangeException` — *startIndex plus length indicates a position not within this instance.* |
| **Examples** | przykładowy kod |
| **Remarks** | szczegóły działania, uwagi, wydajność |
| **Applies to** | wersje platformy |
| **See also** | powiązane tematy |

Kluczowe słowa w opisach: **zero-based** (indeks od 0), **inclusive / exclusive** (włącznie / wyłącznie), **optional** (opcjonalny), **default** (domyślny), **deprecated / obsolete** (przestarzałe — nie używać), **nullable**, **thread-safe**, **overload**, **returns**, **throws**.

## Słownictwo — podstawy programowania

| Angielski | Polski |
|---|---|
| variable / constant | zmienna / stała |
| data type, integer, floating-point, boolean, string, character | typ danych, liczba całkowita, zmiennoprzecinkowa, logiczny, napis, znak |
| array, list, dictionary (map), set, queue, stack | tablica, lista, słownik, zbiór, kolejka, stos |
| loop, iteration, condition, statement, expression | pętla, iteracja, warunek, instrukcja, wyrażenie |
| function, method, parameter, argument, return value | funkcja, metoda, parametr, argument, wartość zwracana |
| class, object, instance, field, property, constructor | klasa, obiekt, instancja, pole, właściwość, konstruktor |
| inheritance, encapsulation, polymorphism, abstraction | dziedziczenie, hermetyzacja, polimorfizm, abstrakcja |
| interface, abstract class, override, overload | interfejs, klasa abstrakcyjna, nadpisanie, przeciążenie |
| access modifier: public, private, protected | modyfikator dostępu |
| exception, throw, catch, stack trace | wyjątek, zgłoś, przechwyć, ślad stosu |
| compile, build, run, debug, deploy, release | kompilować, budować, uruchamiać, debugować, wdrażać, wydanie |
| breakpoint, step over, step into, watch | punkt przerwania, krok nad, krok do wnętrza, obserwacja |
| unit test, assertion, test case, coverage | test jednostkowy, asercja, przypadek testowy, pokrycie |
| repository, commit, branch, merge, pull request | repozytorium, zatwierdzenie zmian, gałąź, scalenie, prośba o scalenie |
| dependency, package, library, framework | zależność, pakiet, biblioteka, framework |
| request, response, endpoint, header, payload | żądanie, odpowiedź, punkt końcowy, nagłówek, treść |
| bug, issue, fix, workaround, regression | błąd, zgłoszenie, poprawka, obejście, regresja |
| requirement, specification, user story, deadline | wymaganie, specyfikacja, historyjka, termin |

## Typowe komunikaty błędów

| Komunikat | Znaczenie | Typowa przyczyna |
|---|---|---|
| `NullReferenceException: Object reference not set to an instance of an object` | odwołanie do `null` | brak `new`, nieustawiona zmienna |
| `IndexOutOfRangeException: Index was outside the bounds of the array` | indeks poza tablicą | pętla `<=` zamiast `<` |
| `FormatException: Input string was not in a correct format` | zły format tekstu przy konwersji | `int.Parse("abc")` |
| `CS0103: The name 'x' does not exist in the current context` | nieznana nazwa | literówka, zmienna spoza zakresu, brak `using` |
| `CS1002: ; expected` | brak średnika | |
| `CS0029: Cannot implicitly convert type 'double' to 'int'` | niejawna konwersja niemożliwa | potrzebne rzutowanie |
| `undefined reference to 'f()'` (C++) | błąd linkera | brak definicji funkcji |
| `Uncaught TypeError: Cannot read properties of undefined (reading 'map')` (JS) | odczyt z `undefined` | dane jeszcze nie pobrane |
| `Module not found: Can't resolve './Komponent'` | brak pliku/modułu | zła ścieżka, wielkość liter |
| `Access to fetch ... has been blocked by CORS policy` | blokada CORS | brak nagłówka na serwerze |
| `npm ERR! code ENOENT` | nie znaleziono pliku | uruchomienie w złym katalogu |
| `Unhandled exception`, `Segmentation fault`, `Stack overflow` | nieobsłużony wyjątek, błąd pamięci, przepełnienie stosu | |

Strategia: przeczytaj **typ błędu**, **komunikat**, **plik i numer linii**, a w śladzie stosu znajdź **pierwszą linię z własnego kodu**.

## Jak czytać dokumentację skutecznie

1. Zacznij od **Summary/Overview** — czy to właściwa metoda?
2. Sprawdź **Parameters** i **Returns** — typy, jednostki, wartości specjalne (`null`, `-1`).
3. Przeczytaj **Exceptions** — jakie błędy trzeba obsłużyć.
4. Skopiuj i uruchom **Example** — najszybszy sposób na zrozumienie.
5. Zwróć uwagę na **wersję** (np. „Available since .NET 6”, „React 18”) i oznaczenia **Deprecated**.
6. Szukaj fraz: „How to …”, „Getting started”, „Quickstart”, „Tutorial”, „API reference”, „FAQ”, „Troubleshooting”.

Rodzaje dokumentacji: **tutorial** (nauka krok po kroku), **how-to guide** (rozwiązanie konkretnego zadania), **reference** (pełny opis API), **explanation/concepts** (wyjaśnienie zasad).

## Pisanie po angielsku w pracy programisty

**Nazwy w kodzie** — w projektach międzynarodowych po angielsku, czytelne, bez skrótów: `calculateTotalPrice`, `isLoggedIn`, `UserRepository`.

**Commit** — tryb rozkazujący, krótko: `Add email validation to registration form`, `Fix null reference in OrderService`.

**Zgłoszenie błędu (issue)**:

```text
Title: Cart total ignores discount code after quantity change

Steps to reproduce:
1. Log in as a customer.
2. Add product A (100 PLN) to the cart.
3. Apply code DISCOUNT10.
4. Change quantity to 2.

Expected result: Total = 180 PLN
Actual result: Total = 200 PLN, discount is removed
Environment: v1.4.2, Chrome 125, Windows 11
```

**Pytanie na forum** (np. Stack Overflow): tytuł opisujący problem, minimalny przykład kodu, pełny komunikat błędu, co już sprawdzono, wersje narzędzi. Uprzejme zwroty: *Could you please…*, *I'm trying to…*, *I expected … but got …*, *Thanks in advance*.

## Narzędzia pomocnicze

- słowniki techniczne (Cambridge, Merriam-Webster), tłumacze (DeepL) — z rozwagą przy terminach technicznych,
- przełączenie języka dokumentacji Microsoft Learn na angielski (często pełniejszy i aktualniejszy),
- wyszukiwanie komunikatu błędu w cudzysłowie,
- **README** i **CHANGELOG** w repozytoriach bibliotek.

## Na egzaminie

- Struktura dokumentacji: Summary, Parameters, Returns, Exceptions, Examples, Remarks.
- Znaczenie: zero-based, inclusive/exclusive, optional, default, deprecated, overload.
- Rozumienie komunikatów: `NullReferenceException`, `IndexOutOfRangeException`, `FormatException`, CORS, `undefined`.
- Słownictwo OOP, testów, Gita i HTTP po angielsku.

## Sprawdź się

1. Co oznacza w dokumentacji *zero-based index*?
2. Przetłumacz: *This method is deprecated and will be removed in a future version.*
3. Co oznacza komunikat *Object reference not set to an instance of an object* i jaka jest typowa przyczyna?
4. W której sekcji dokumentacji metody sprawdzisz, jakie błędy może zgłosić?
5. Zapisz po angielsku tytuł zgłoszenia błędu: przycisk „Zapisz” nie działa po odświeżeniu strony.

**Odpowiedzi:** 1. Indeks liczony od zera — pierwszy element ma indeks 0. 2. „Ta metoda jest przestarzała i zostanie usunięta w przyszłej wersji.” 3. Próbujemy użyć obiektu, który jest `null` (np. zmienna nie została zainicjowana przez `new` albo dane nie zostały wczytane). 4. W sekcji Exceptions. 5. Np. „Save button does not work after page refresh”.
