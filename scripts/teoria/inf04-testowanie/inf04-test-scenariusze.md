**W skrócie:** **scenariusz testowy** opisuje, *co* sprawdzamy (np. „logowanie użytkownika”), a **przypadek testowy (test case)** — *jak dokładnie*: warunki wstępne, kroki, dane wejściowe i **oczekiwany wynik**. Przypadki projektuje się technikami: **klasy równoważności**, **wartości brzegowe**, **tablice decyzyjne**, **przejścia stanów**. Testy planuje się w **planie testów** (zakres, podejście, środowisko, kryteria zakończenia), a wyniki zapisuje — każdy przypadek dostaje status: zaliczony, niezaliczony, zablokowany, nieuruchomiony.

## Pojęcia

| Pojęcie | Znaczenie |
|---|---|
| **plan testów** | dokument: co, jak, kiedy, kto i w jakim środowisku testuje; kryteria wejścia i zakończenia |
| **scenariusz testowy** | ogólna funkcja lub ścieżka do sprawdzenia („złożenie zamówienia”) |
| **przypadek testowy** | konkretny test z krokami, danymi i oczekiwanym wynikiem |
| **zestaw testów (test suite)** | grupa przypadków (np. wszystkie testy logowania) |
| **dane testowe** | wartości używane w testach |
| **oczekiwany / rzeczywisty wynik** | co powinno się stać / co się stało |
| **defekt (błąd)** | różnica między oczekiwanym a rzeczywistym wynikiem |

## Szablon przypadku testowego

| Pole | Przykład |
|---|---|
| **ID** | TC-LOG-03 |
| **Tytuł** | Logowanie z błędnym hasłem |
| **Priorytet** | wysoki |
| **Warunki wstępne** | istnieje konto ola@test.pl z hasłem `Tajne123!`; użytkownik niezalogowany |
| **Kroki** | 1. Otwórz stronę logowania. 2. Wpisz e-mail ola@test.pl. 3. Wpisz hasło `zle`. 4. Kliknij „Zaloguj”. |
| **Dane testowe** | e-mail: ola@test.pl, hasło: zle |
| **Oczekiwany wynik** | komunikat „Nieprawidłowy e-mail lub hasło”, użytkownik pozostaje na stronie logowania, pole hasła wyczyszczone |
| **Rzeczywisty wynik** | (wypełnia tester) |
| **Status** | zaliczony / niezaliczony / zablokowany |
| **Środowisko** | Chrome 125, Windows 11, wersja aplikacji 1.3.0 |

Kroki muszą być **jednoznaczne i powtarzalne** — inna osoba wykonująca test ma uzyskać ten sam wynik. Oczekiwany wynik musi być **sprawdzalny** („pojawia się komunikat X”, a nie „działa poprawnie”).

## Techniki projektowania przypadków testowych

### Klasy równoważności

Dzielimy dane wejściowe na grupy, które program powinien traktować **tak samo**, i testujemy po jednym przedstawicielu z każdej.

Pole „wiek” (dozwolone 18–65):

| Klasa | Przykład | Oczekiwany wynik |
|---|---|---|
| poprawna 18–65 | 30 | akceptacja |
| za mała (poniżej 18) | 10 | błąd „Wiek 18–65” |
| za duża (powyżej 65) | 80 | błąd |
| niebędąca liczbą | „abc” | błąd „Podaj liczbę” |
| pusta | (puste) | błąd „Pole wymagane” |

### Wartości brzegowe

Błędy najczęściej kryją się **na granicach** przedziałów (`<` zamiast `<=`). Testujemy wartość graniczną i jej sąsiadów:

| Wartości | Oczekiwanie |
|---|---|
| 17 | odrzucona |
| **18** | **przyjęta** |
| 19 | przyjęta |
| 64 | przyjęta |
| **65** | **przyjęta** |
| 66 | odrzucona |

Inne granice: pusta lista, jeden element, maksymalna długość napisu (np. 50 i 51 znaków), 0, liczby ujemne, data 29 lutego.

### Tablica decyzyjna

Gdy wynik zależy od **kombinacji warunków**:

| Warunek / reguła | R1 | R2 | R3 | R4 |
|---|---|---|---|---|
| klient ma kartę stałego klienta | T | T | N | N |
| zamówienie powyżej 200 zł | T | N | T | N |
| **rabat** | **15%** | **10%** | **5%** | **0%** |

Każda kolumna = jeden przypadek testowy.

### Przejścia stanów

Dla obiektów zmieniających stan (zamówienie: nowe → opłacone → wysłane → dostarczone; anulowanie możliwe tylko przed wysłaniem). Testujemy **dozwolone** przejścia i próby **niedozwolonych** (np. anulowanie wysłanego zamówienia — oczekiwany błąd).

### Inne

- **zgadywanie błędów** — oparte na doświadczeniu (puste pola, spacje na początku, polskie znaki, bardzo długi tekst, podwójne kliknięcie, brak sieci),
- **testy eksploracyjne** — swobodne badanie aplikacji z celem i ograniczonym czasem, z notowaniem obserwacji,
- **przypadki użycia** — testowanie ścieżki głównej i ścieżek alternatywnych z opisu wymagań.

## Ścieżki pozytywne i negatywne

| Ścieżka pozytywna (happy path) | Ścieżki negatywne |
|---|---|
| poprawne dane, oczekiwany przebieg | błędne dane, brak danych, przekroczone limity, brak uprawnień, brak sieci |
| sprawdza, że funkcja **działa** | sprawdza, że system **poprawnie odmawia** i wyświetla zrozumiały komunikat |

Dobry zestaw zawiera obie — wiele błędów ujawnia się dopiero przy danych niepoprawnych.

## Przykład — scenariusz „Dodanie produktu do koszyka”

| ID | Przypadek | Dane | Oczekiwany wynik |
|---|---|---|---|
| TC-K-01 | dodanie dostępnego produktu | ilość 1 | licznik koszyka 1, suma = cena |
| TC-K-02 | ponowne dodanie tego samego | ilość 1 | jedna pozycja, ilość 2 |
| TC-K-03 | ilość 0 | 0 | komunikat o błędzie, koszyk bez zmian |
| TC-K-04 | ilość większa niż stan magazynu (5) | 6 | komunikat „Dostępnych 5 szt.” |
| TC-K-05 | ilość równa stanowi | 5 | dodano 5 szt. |
| TC-K-06 | produkt niedostępny | — | przycisk „Dodaj” nieaktywny |
| TC-K-07 | odświeżenie strony | — | zawartość koszyka zachowana |

## Poziomy i rodzaje testów

| Poziom | Co sprawdza | Kto |
|---|---|---|
| **jednostkowe** | pojedyncze funkcje i klasy | programista (xUnit, Jest) |
| **integracyjne** | współpracę modułów (API + baza) | programista / tester |
| **systemowe** | cały system względem wymagań | tester |
| **akceptacyjne** (UAT) | czy system spełnia oczekiwania klienta | klient / użytkownicy |

| Rodzaj | Opis |
|---|---|
| **funkcjonalne** | *co* system robi — zgodność z wymaganiami |
| **niefunkcjonalne** | *jak* działa — wydajność, bezpieczeństwo, użyteczność |
| **regresyjne** | czy zmiana nie zepsuła tego, co działało |
| **dymne (smoke)** | szybkie sprawdzenie najważniejszych funkcji po wdrożeniu |
| **czarnej skrzynki** | bez znajomości kodu — wejście i wyjście |
| **białej skrzynki** | na podstawie kodu — pokrycie instrukcji i gałęzi |

## Na egzaminie

- Przypadek testowy: **ID, warunki wstępne, kroki, dane, oczekiwany wynik**, status.
- Klasy równoważności — po jednym przedstawicielu z grupy; wartości brzegowe — granica i sąsiedzi.
- Testuj ścieżki **pozytywne i negatywne**.
- Poziomy: jednostkowe → integracyjne → systemowe → akceptacyjne.
- Oczekiwany wynik musi być konkretny i sprawdzalny.

## Sprawdź się

1. Pole przyjmuje liczby od 1 do 100. Podaj wartości brzegowe do przetestowania.
2. Wymień klasy równoważności dla pola „kod pocztowy” w formacie `00-000`.
3. Co jest nie tak z oczekiwanym wynikiem „aplikacja działa poprawnie”?
4. Czym różni się scenariusz testowy od przypadku testowego?
5. Jaki rodzaj testów wykonasz po poprawce błędu, by upewnić się, że nic innego się nie zepsuło?

**Odpowiedzi:** 1. 0, 1, 2 oraz 99, 100, 101. 2. Np. poprawny kod (31-042), zły format (31042, 3-1042), litery (ab-cde), za krótki/za długi, puste pole. 3. Jest niesprawdzalny — trzeba opisać konkretny efekt (komunikat, zmiana na ekranie, zapis w bazie). 4. Scenariusz opisuje ogólnie, co sprawdzamy (funkcję, ścieżkę), przypadek testowy — konkretne kroki, dane i oczekiwany wynik. 5. Testy regresyjne.
