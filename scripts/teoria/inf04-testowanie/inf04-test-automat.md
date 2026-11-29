**W skrócie:** **automatyzacja testów** polega na zapisaniu testów jako kodu, który uruchamia się bez udziału człowieka — szybko, powtarzalnie i przy każdej zmianie. Najwięcej korzyści daje przy **testach regresyjnych** (sprawdzanie, czy zmiana niczego nie zepsuła), testach jednostkowych i integracyjnych. Testy uruchamia **ciągła integracja (CI)** — np. GitHub Actions, GitLab CI, Azure DevOps — automatycznie po każdym `git push` i przed scaleniem zmian. Nie wszystko warto automatyzować: testy eksploracyjne, ocena wyglądu i użyteczności zostają ręczne.

## Testy ręczne a automatyczne

| | Ręczne | Automatyczne |
|---|---|---|
| Koszt przygotowania | niski | wyższy (pisanie i utrzymanie kodu testów) |
| Koszt powtórzenia | wysoki (czas testera) | prawie zerowy |
| Szybkość | wolne | sekundy–minuty |
| Powtarzalność | zależna od człowieka | identyczna za każdym razem |
| Dobre do | testów eksploracyjnych, użyteczności, oceny wyglądu, jednorazowych sprawdzeń | regresji, testów jednostkowych, API, obciążeniowych, ścieżek krytycznych |
| Wykrywa | nieoczekiwane problemy, „coś tu dziwnie wygląda” | tylko to, co zostało zapisane w asercjach |

**Kiedy automatyzować:** test będzie uruchamiany **wiele razy**, sprawdza stabilną funkcję, ma jednoznaczny wynik, ręcznie byłby żmudny (wiele kombinacji danych).

## Co można zautomatyzować

| Poziom | Narzędzia | Przykład |
|---|---|---|
| **jednostkowe** | xUnit/NUnit/MSTest (C#), JUnit (Java), Jest/Vitest (JS), Google Test (C++), pytest (Python) | funkcja licząca rabat |
| **integracyjne** | te same + baza testowa, `WebApplicationFactory` (ASP.NET Core), Testcontainers | API zapisuje zamówienie w bazie |
| **API** | Postman/Newman, REST Assured, testy HTTP w kodzie | `POST /api/produkty` zwraca 201 |
| **E2E / UI** | Playwright, Cypress, Selenium, Appium | rejestracja i zakup w przeglądarce |
| **wydajnościowe** | k6, JMeter, Gatling | 500 użytkowników na stronie produktu |
| **statyczna analiza** | lintery (ESLint), analizatory (Roslyn, SonarQube), sprawdzanie typów (TypeScript) | nieużywane zmienne, potencjalne błędy |
| **bezpieczeństwa** | `npm audit`, Dependabot, CodeQL, OWASP ZAP | podatne biblioteki |

## Ciągła integracja (CI) i dostarczanie (CD)

**CI (Continuous Integration)** — każda zmiana wysłana do repozytorium jest automatycznie **budowana i testowana**. Zespół szybko dowiaduje się, że coś się zepsuło.

**CD (Continuous Delivery / Deployment)** — po przejściu testów aplikacja jest automatycznie przygotowana do wdrożenia (delivery) albo od razu wdrażana (deployment).

```text
git push → [CI] pobranie kodu → instalacja zależności → kompilacja → lint
         → testy jednostkowe → testy integracyjne → raport → (CD) wdrożenie na środowisko testowe
```

Przykład — GitHub Actions dla projektu .NET:

```yaml
# .github/workflows/testy.yml
name: Testy
on: [push, pull_request]
jobs:
  testy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-dotnet@v4
        with:
          dotnet-version: "8.0.x"
      - run: dotnet restore
      - run: dotnet build --no-restore
      - run: dotnet test --no-build --verbosity normal
```

Dla projektu React:

```yaml
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - run: npm ci                 # czysta instalacja z package-lock.json
      - run: npm run lint
      - run: npm test -- --watchAll=false
      - run: npm run build
```

Repozytorium może **blokować scalenie** pull requesta, dopóki testy nie przejdą (ochrona gałęzi `main`).

## Dobre praktyki automatyzacji

- **Piramida testów**: najwięcej szybkich testów jednostkowych, mniej integracyjnych, najmniej E2E.
- Testy **niezależne** od siebie i od kolejności uruchamiania; każdy przygotowuje i sprząta własne dane.
- **Deterministyczne** — bez losowości i zależności od aktualnej daty (czas i generatory losowe się podstawia).
- Bez zależności od zewnętrznych usług — **atrapy (mock, stub)** zamiast prawdziwego API płatności czy poczty.
- **Szybkie** — wolny zestaw testów zniechęca do uruchamiania.
- **Czytelne nazwy** i komunikaty — z wyniku od razu wiadomo, co nie działa.
- **Niestabilne testy** (*flaky* — raz przechodzą, raz nie) naprawia się od razu albo wyłącza z opisem; ignorowane podważają zaufanie do całego zestawu.
- Testy są **kodem** — w repozytorium, przeglądane i utrzymywane jak kod aplikacji.

## Atrapy (test doubles)

| Rodzaj | Rola |
|---|---|
| **dummy** | obiekt tylko do wypełnienia parametru |
| **stub** | zwraca z góry ustalone dane („serwer zwraca listę 3 produktów”) |
| **mock** | dodatkowo sprawdza, **czy i jak** został wywołany |
| **fake** | uproszczona działająca implementacja (baza w pamięci) |
| **spy** | prawdziwy obiekt, który rejestruje wywołania |

Biblioteki: Moq/NSubstitute (C#), Mockito (Java), `jest.fn()` / `vi.fn()` (JS).

## Pokrycie kodu (code coverage)

Procent kodu wykonanego przez testy: **instrukcji, gałęzi, funkcji, linii**. Narzędzia: `jest --coverage`, Coverlet + ReportGenerator (.NET). Wysokie pokrycie **nie gwarantuje** poprawności (test może wykonać kod bez sensownej asercji), ale niskie wskazuje nieprzetestowane obszary. Rozsądny cel zależy od projektu — ważniejsze jest pokrycie logiki krytycznej.

## TDD i BDD

- **TDD** (Test-Driven Development) — najpierw test, potem kod: czerwony → zielony → refaktoryzacja.
- **BDD** (Behavior-Driven Development) — scenariusze w języku zbliżonym do naturalnego (**Gherkin**), zrozumiałe dla klienta, automatyzowane narzędziami (SpecFlow/Reqnroll, Cucumber):

```gherkin
Funkcja: Koszyk
  Scenariusz: Darmowa dostawa od 200 zł
    Zakładając, że w koszyku są produkty za 210 zł
    Gdy przechodzę do podsumowania
    Wtedy koszt dostawy wynosi 0 zł
```

## Korzyści i koszty

| Korzyści | Koszty i ryzyka |
|---|---|
| szybkie wykrywanie regresji | czas pisania testów |
| odwaga do refaktoryzacji | utrzymanie testów przy zmianach interfejsu |
| testy jako żywa dokumentacja zachowania | fałszywe poczucie bezpieczeństwa przy słabych asercjach |
| krótszy cykl wydań | niestabilne testy E2E |

## Na egzaminie

- Automatyzuje się testy powtarzalne: **regresyjne**, jednostkowe, integracyjne, API, obciążeniowe.
- Ręcznie zostają: eksploracyjne, użyteczności, ocena wyglądu.
- **CI** — automatyczne budowanie i testowanie po każdym `push` (GitHub Actions, GitLab CI, Azure DevOps).
- Atrapy (mock/stub) zastępują zależności zewnętrzne.
- Piramida testów; testy niezależne, szybkie, deterministyczne.

## Sprawdź się

1. Które testy warto zautomatyzować w pierwszej kolejności?
2. Czym jest ciągła integracja (CI)?
3. Test raz przechodzi, raz nie, bez zmian w kodzie. Jak nazywa się taki test i co z nim zrobić?
4. Czym różni się stub od mocka?
5. Czy 100% pokrycia kodu oznacza brak błędów? Uzasadnij.

**Odpowiedzi:** 1. Testy uruchamiane najczęściej i sprawdzające krytyczne funkcje — zwłaszcza regresyjne i jednostkowe dla logiki biznesowej. 2. Praktyka, w której każda zmiana wysłana do repozytorium jest automatycznie budowana i testowana. 3. Test niestabilny (flaky) — trzeba ustalić przyczynę (zależność od czasu, kolejności, sieci) i naprawić go albo tymczasowo wyłączyć z opisem. 4. Stub tylko zwraca ustalone dane, mock dodatkowo pozwala sprawdzić, czy i z jakimi argumentami został wywołany. 5. Nie — kod może być wykonany przez testy bez sprawdzenia poprawności wyniku, a testy mogą nie obejmować wszystkich kombinacji danych i błędów w wymaganiach.
