**W skrócie:** **środowisko testowe** to sprzęt, system operacyjny, oprogramowanie, konfiguracja, sieć i **dane testowe**, w których wykonuje się testy. Powinno być **odizolowane od produkcji** (testy nie mogą psuć prawdziwych danych ani wysyłać e-maili do klientów), **powtarzalne** (każdy tester i serwer CI ma to samo) i **możliwie podobne do produkcji**. Typowe środowiska: **deweloperskie → testowe (QA) → przedprodukcyjne (staging) → produkcyjne**. Narzędzia: maszyny wirtualne, **kontenery Docker**, emulatory urządzeń, bazy z danymi testowymi, zmienne środowiskowe i osobne pliki konfiguracji.

## Elementy środowiska testowego

| Element | Przykład |
|---|---|
| **sprzęt** | komputer, serwer, telefon testowy, tablet |
| **system operacyjny** | Windows 11, Ubuntu 24.04, Android 13 (API 33), iOS 17 |
| **środowisko uruchomieniowe** | .NET 8 Runtime, Node.js 20, JRE 21 |
| **serwer aplikacji / WWW** | Kestrel, IIS, nginx, Apache |
| **baza danych** | MySQL/SQL Server w wersji zgodnej z produkcją, z danymi testowymi |
| **przeglądarki** | Chrome, Firefox, Edge, Safari — konkretne wersje |
| **emulatory / symulatory** | Android Emulator, symulator iOS |
| **usługi zewnętrzne** | **piaskownice** (sandbox) bramek płatności, testowy serwer pocztowy, atrapy API |
| **narzędzia testowe** | frameworki testów, Postman, JMeter/k6, Playwright |
| **konfiguracja** | adresy, porty, łańcuchy połączeń, flagi funkcji |
| **dane testowe** | konta użytkowników z różnymi rolami, produkty, przypadki brzegowe |

## Środowiska w cyklu wytwarzania

| Środowisko | Kto i po co | Dane |
|---|---|---|
| **deweloperskie** (dev, lokalne) | programista — pisanie i testy jednostkowe | dowolne, lokalne |
| **testowe** (test, QA) | testerzy — testy funkcjonalne, integracyjne, regresyjne | testowe, często resetowane |
| **przedprodukcyjne** (staging, pre-prod) | ostatnia weryfikacja przed wdrożeniem, testy akceptacyjne, wydajnościowe | zbliżone do produkcyjnych (zanonimizowane) |
| **produkcyjne** (prod) | prawdziwi użytkownicy | prawdziwe |

Zasada: **nie testuje się na produkcji** (poza ostrożnymi testami dymnymi po wdrożeniu i monitorowaniem).

## Przygotowanie środowiska — krok po kroku

1. **Ustal wymagania** na podstawie planu testów: systemy, wersje, urządzenia, przeglądarki, dane.
2. **Zainstaluj i skonfiguruj** oprogramowanie w wersjach zgodnych z produkcją (lub zapisanych w dokumentacji).
3. **Przygotuj bazę danych**: schemat (migracje), **dane testowe** (skrypt *seed*), konta testowe dla każdej roli.
4. **Odizoluj usługi zewnętrzne**: tryb sandbox płatności, przechwytywanie poczty (np. MailHog/Mailpit), atrapy API.
5. **Skonfiguruj aplikację** dla środowiska testowego (osobny `appsettings.Testing.json`, `.env.test`).
6. **Zweryfikuj** środowisko testem dymnym (aplikacja startuje, logowanie działa, połączenie z bazą jest).
7. **Udokumentuj** konfigurację, żeby dało się ją odtworzyć.
8. Zapewnij możliwość **resetu** do stanu początkowego przed kolejnym cyklem testów.

## Konfiguracja zależna od środowiska

### .NET

```text
appsettings.json                 — wspólne ustawienia
appsettings.Development.json     — nadpisania dla Development
appsettings.Testing.json         — dla środowiska testowego
appsettings.Production.json      — dla produkcji
```

Wybór przez zmienną środowiskową **`ASPNETCORE_ENVIRONMENT`** (lub `DOTNET_ENVIRONMENT`): `Development`, `Testing`, `Staging`, `Production`.

```csharp
if (app.Environment.IsDevelopment())
    app.UseDeveloperExceptionPage();          // szczegóły błędów tylko poza produkcją
```

### JavaScript / React

```text
.env                 — domyślne
.env.development     — npm run dev / npm start
.env.test            — npm test
.env.production      — npm run build
```

```text
VITE_API_URL=http://localhost:5080        # Vite: zmienne z prefiksem VITE_
REACT_APP_API_URL=http://localhost:5080   # Create React App: prefiks REACT_APP_
```

Pliki `.env` z prawdziwymi sekretami **nie trafiają do repozytorium** (`.gitignore`); w repozytorium jest `.env.example` z opisem zmiennych.

## Dane testowe

- **syntetyczne** — wygenerowane (np. biblioteka Bogus w C#, Faker w JS): „Jan Testowy”, `test1@example.com`,
- **zanonimizowane kopie produkcji** — realistyczne, ale bez danych osobowych (**RODO** — nie wolno używać prawdziwych danych klientów bez podstawy prawnej),
- muszą obejmować przypadki **brzegowe**: puste wartości, bardzo długie teksty, polskie znaki, daty graniczne, duże ilości (stronicowanie),
- konta testowe dla każdej **roli** (gość, użytkownik, administrator),
- **odtwarzalne** — skrypt tworzący dane od zera.

```sql
-- seed.sql — dane testowe
INSERT INTO uzytkownicy (email, haslo_hash, rola) VALUES
  ('admin@test.local', '<hash>', 'admin'),
  ('uczen@test.local', '<hash>', 'uczen');
INSERT INTO produkty (nazwa, cena, stan) VALUES
  ('Produkt zwykły', 49.99, 10),
  ('Produkt niedostępny', 19.99, 0),
  ('Produkt z bardzo długą nazwą, która sprawdza zawijanie tekstu w interfejsie', 5.00, 3);
```

## Wirtualizacja i kontenery

| Rozwiązanie | Opis | Zastosowanie |
|---|---|---|
| **maszyna wirtualna** (Hyper-V, VirtualBox, VMware) | pełny system operacyjny w wirtualnym sprzęcie | testy na innych systemach, izolowane środowiska |
| **kontener Docker** | lekka izolacja aplikacji z zależnościami, współdzielone jądro systemu | baza danych, API, całe środowisko jednym poleceniem |
| **emulator / symulator** | wirtualne urządzenie mobilne | testy MAUI/Android/iOS |
| **chmura** | środowiska tworzone na żądanie | staging, testy obciążeniowe |

```yaml
# docker-compose.yml — baza i API do testów
services:
  db:
    image: mysql:8.0
    environment:
      MYSQL_DATABASE: sklep_test
      MYSQL_ROOT_PASSWORD: test_haslo_tylko_lokalnie
    ports: ["3307:3306"]
  api:
    build: ./api
    environment:
      ASPNETCORE_ENVIRONMENT: Testing
      ConnectionStrings__Sklep: "Server=db;Database=sklep_test;User=root;Password=test_haslo_tylko_lokalnie"
    depends_on: [db]
    ports: ["5080:8080"]
```

`docker compose up -d` — całe środowisko gotowe; `docker compose down -v` — usunięcie razem z danymi. Każdy członek zespołu i serwer CI ma identyczne środowisko („u mnie działa” przestaje być problemem).

## Urządzenia i przeglądarki — macierz testów

| | Chrome | Firefox | Edge | Safari |
|---|---|---|---|---|
| Windows 11 | ✔ | ✔ | ✔ | — |
| macOS | ✔ | | | ✔ |
| Android 13 | ✔ | | | — |
| iOS 17 | | | | ✔ |

Nie trzeba testować wszystkich kombinacji — wybiera się te używane przez grupę docelową (statystyki odwiedzin) i najbardziej ryzykowne. Usługi chmurowe (BrowserStack, LambdaTest) udostępniają wiele prawdziwych urządzeń.

## Na egzaminie

- Środowisko testowe = sprzęt, system, oprogramowanie, konfiguracja, sieć i **dane testowe**.
- Odizolowane od produkcji, powtarzalne, zbliżone do produkcji.
- Środowiska: dev → test/QA → staging → produkcja.
- Konfiguracja przez zmienne środowiskowe i osobne pliki (`appsettings.Testing.json`, `.env.test`).
- Dane testowe syntetyczne lub zanonimizowane (RODO), z przypadkami brzegowymi; Docker/VM/emulatory.

## Sprawdź się

1. Dlaczego środowisko testowe powinno być odizolowane od produkcyjnego?
2. Jak w ASP.NET Core aplikacja rozpoznaje, w jakim środowisku działa?
3. Czy do testów można skopiować bazę produkcyjną z danymi klientów? Uzasadnij.
4. Do czego w testach przydaje się Docker?
5. Jak przetestować płatności, nie obciążając prawdziwych kart?

**Odpowiedzi:** 1. Żeby testy nie zmieniały ani nie niszczyły prawdziwych danych, nie wysyłały wiadomości do klientów i nie wpływały na działanie systemu dla użytkowników. 2. Po zmiennej środowiskowej `ASPNETCORE_ENVIRONMENT` (np. Development, Testing, Production) i odpowiadającym jej pliku `appsettings.{Środowisko}.json`. 3. Nie bez anonimizacji — dane osobowe chroni RODO; używa się danych syntetycznych lub zanonimizowanych. 4. Do szybkiego, powtarzalnego uruchomienia identycznego środowiska (baza, API, usługi) na każdym komputerze i w CI. 5. Użyć trybu testowego (sandbox) bramki płatniczej z testowymi danymi kart.
