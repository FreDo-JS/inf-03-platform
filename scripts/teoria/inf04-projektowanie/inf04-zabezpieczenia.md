**W skrócie:** bezpieczeństwo planuje się **od początku projektu** (*security by design*), a nie dokleja na końcu. Cele bezpieczeństwa to triada **CIA**: **poufność** (dane widzą tylko uprawnieni), **integralność** (dane nie są zmieniane bez zgody), **dostępność** (system działa, gdy jest potrzebny). Planowanie obejmuje: rozpoznanie zagrożeń (**modelowanie zagrożeń**), uwierzytelnianie i autoryzację, walidację danych, szyfrowanie, bezpieczne przechowywanie haseł, logowanie zdarzeń, kopie zapasowe i aktualizacje zależności.

## Triada CIA i pojęcia pokrewne

| Cecha | Znaczenie | Zagrożenie | Zabezpieczenie |
|---|---|---|---|
| **Poufność** | dane dostępne tylko uprawnionym | wyciek bazy, podsłuch | szyfrowanie, kontrola dostępu |
| **Integralność** | dane nie zostały nieuprawnienie zmienione | modyfikacja w transmisji, SQL injection | sumy kontrolne, podpisy, walidacja |
| **Dostępność** | system działa i odpowiada | atak DDoS, awaria serwera | kopie zapasowe, redundancja, limity żądań |
| Rozliczalność | wiadomo, kto co zrobił | — | dzienniki zdarzeń (logi) |
| Niezaprzeczalność | nadawca nie wyprze się operacji | — | podpis cyfrowy |

## Uwierzytelnianie a autoryzacja

| | Uwierzytelnianie (authentication) | Autoryzacja (authorization) |
|---|---|---|
| Pytanie | **kim jesteś?** | **co ci wolno?** |
| Mechanizmy | login + hasło, MFA, klucz sprzętowy, biometria, logowanie przez Google/Microsoft (OAuth / OpenID Connect) | role (admin, użytkownik), uprawnienia, właściciel zasobu |
| Błąd HTTP | **401** Unauthorized | **403** Forbidden |

**Uwierzytelnianie wieloskładnikowe (MFA)** łączy co najmniej dwa składniki: coś, co **wiesz** (hasło), coś, co **masz** (telefon, klucz), coś, czym **jesteś** (odcisk palca).

Zasada **najmniejszych uprawnień**: każdy użytkownik, proces i konto bazy danych dostaje tylko te uprawnienia, których naprawdę potrzebuje. Aplikacja nie łączy się z bazą jako `root`.

## Hasła

- **Nigdy** nie przechowuje się haseł jawnym tekstem ani zaszyfrowanych (szyfr da się odwrócić).
- Przechowuje się **skrót (hash)** wyliczony funkcją przeznaczoną do haseł: **bcrypt**, **Argon2**, **PBKDF2** — celowo wolną, z **solą** (losowa wartość dla każdego hasła, chroni przed tablicami tęczowymi).
- MD5 i SHA-1 (a nawet zwykłe SHA-256) **nie nadają się** do haseł — są za szybkie.
- Wymagania: minimalna długość (min. 8–12 znaków), sprawdzanie haseł z wycieków, blokada lub opóźnienie po wielu nieudanych próbach.

```csharp
// ASP.NET Core Identity robi to za nas; ręcznie np. pakietem BCrypt.Net-Next:
string hash = BCrypt.Net.BCrypt.HashPassword(haslo);
bool ok = BCrypt.Net.BCrypt.Verify(podaneHaslo, hash);
```

## Najczęstsze podatności (OWASP Top 10 — wybór)

| Podatność | Opis | Ochrona |
|---|---|---|
| **Wstrzyknięcia (SQL injection)** | dane użytkownika doklejone do zapytania | **zapytania parametryzowane**, ORM |
| **XSS** | wstrzyknięty skrypt wykonuje się w przeglądarce innego użytkownika | kodowanie wyjścia (escaping), CSP, unikanie `innerHTML` / `dangerouslySetInnerHTML` |
| **Błędna kontrola dostępu** | użytkownik zmienia `id` w adresie i widzi cudze dane | sprawdzanie uprawnień na serwerze przy **każdym** żądaniu |
| **Błędy kryptograficzne** | dane przesyłane bez HTTPS, słabe szyfrowanie | HTTPS/TLS, sprawdzone biblioteki |
| **Błędna konfiguracja** | domyślne hasła, włączony tryb debugowania na produkcji, szczegółowe komunikaty błędów | utwardzanie konfiguracji, osobne ustawienia produkcyjne |
| **Podatne zależności** | stara wersja biblioteki ze znaną luką | aktualizacje, `npm audit`, `dotnet list package --vulnerable` |
| **CSRF** | obca strona wysyła żądanie w imieniu zalogowanego | tokeny anty-CSRF, ciasteczka `SameSite` |

```csharp
// ŹLE — SQL injection
var sql = "SELECT * FROM Uzytkownicy WHERE Login = '" + login + "'";

// DOBRZE — parametr
using var cmd = new SqlCommand("SELECT * FROM Uzytkownicy WHERE Login = @login", conn);
cmd.Parameters.AddWithValue("@login", login);
```

## Walidacja danych

- **Każde wejście jest niezaufane**: formularze, parametry adresu, nagłówki, pliki, dane z API.
- Walidacja po stronie klienta jest dla wygody, **decyduje serwer**.
- **Biała lista** (dozwolone wartości i formaty) jest lepsza niż czarna lista (zakazane znaki).
- Pliki przesyłane przez użytkownika: limit rozmiaru, sprawdzenie typu, losowa nazwa, zapis poza katalogiem publicznym.

## Ochrona danych

| Stan danych | Zabezpieczenie |
|---|---|
| w transmisji | **HTTPS (TLS)** wszędzie |
| w spoczynku | szyfrowanie dysku lub kolumn z danymi wrażliwymi |
| sekrety aplikacji | zmienne środowiskowe, menedżer sekretów, **nigdy w repozytorium** (`.gitignore`) |
| dane osobowe | **RODO**: minimalizacja zakresu, cel przetwarzania, prawo do usunięcia |

## Modelowanie zagrożeń — STRIDE

| Litera | Zagrożenie | Cecha naruszona |
|---|---|---|
| **S**poofing | podszywanie się | uwierzytelnianie |
| **T**ampering | manipulacja danymi | integralność |
| **R**epudiation | wypieranie się działań | rozliczalność |
| **I**nformation disclosure | ujawnienie informacji | poufność |
| **D**enial of service | odmowa usługi | dostępność |
| **E**levation of privilege | podniesienie uprawnień | autoryzacja |

Kroki planowania: 1) zidentyfikuj zasoby (co chronimy: dane klientów, płatności), 2) narysuj przepływ danych i granice zaufania, 3) wypisz zagrożenia (STRIDE), 4) oceń ryzyko (prawdopodobieństwo × skutek), 5) dobierz zabezpieczenia, 6) przetestuj.

## Pozostałe elementy planu

- **Logowanie zdarzeń**: logowania (udane i nieudane), zmiany uprawnień, błędy — **bez** haseł i pełnych danych kart w logach.
- **Kopie zapasowe** — zasada **3-2-1**: 3 kopie, na 2 różnych nośnikach, 1 poza siedzibą; regularne testy odtwarzania.
- **Aktualizacje** systemu, frameworka i bibliotek.
- **Obsługa błędów**: użytkownik widzi ogólny komunikat, szczegóły trafiają do logu.
- **Ograniczanie liczby żądań** (rate limiting) — ochrona przed zgadywaniem haseł i przeciążeniem.
- **Testy bezpieczeństwa**: przegląd kodu, skanery (OWASP ZAP), testy penetracyjne.

## Na egzaminie

- CIA: poufność, integralność, dostępność.
- Uwierzytelnianie = kim jesteś (401), autoryzacja = co ci wolno (403).
- Hasła: skrót bcrypt/Argon2 z solą, nigdy jawnie ani MD5.
- SQL injection → zapytania parametryzowane; XSS → kodowanie wyjścia.
- Walidacja ostateczna zawsze na serwerze; zasada najmniejszych uprawnień.

## Sprawdź się

1. Czym różni się uwierzytelnianie od autoryzacji?
2. Dlaczego hasło przechowuje się jako skrót bcrypt, a nie zaszyfrowane algorytmem AES?
3. Użytkownik zmienia w adresie `/faktury/105` na `/faktury/106` i widzi cudzą fakturę. Jak nazywa się ta podatność i jak ją usunąć?
4. Jak zabezpieczyć zapytanie SQL z loginem podanym przez użytkownika?
5. Na czym polega zasada kopii 3-2-1?

**Odpowiedzi:** 1. Uwierzytelnianie potwierdza tożsamość (kim jesteś), autoryzacja decyduje o uprawnieniach (co ci wolno). 2. Szyfrowanie da się odwrócić kluczem; skrót jest jednokierunkowy, a bcrypt jest celowo wolny i używa soli. 3. Błędna kontrola dostępu (IDOR); serwer przy każdym żądaniu musi sprawdzić, czy faktura należy do zalogowanego użytkownika. 4. Zapytaniem parametryzowanym (`@login` + `Parameters.AddWithValue`) albo przez ORM. 5. Trzy kopie danych, na dwóch różnych nośnikach, w tym jedna poza siedzibą.
