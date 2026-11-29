**W skrócie:** wykryty błąd (defekt) zgłasza się w **systemie śledzenia błędów** — np. **Jira**, **Bugzilla**, GitHub Issues, Azure DevOps, Redmine, Mantis. Dobre zgłoszenie pozwala programiście **odtworzyć** błąd bez dopytywania: ma zwięzły **tytuł**, **kroki reprodukcji**, **oczekiwany i rzeczywisty wynik**, **środowisko** (wersja aplikacji, system, przeglądarka), **ważność (severity)** i **priorytet**, a także zrzuty ekranu lub logi. Błąd przechodzi przez **cykl życia**: nowy → przypisany → w trakcie → naprawiony → zweryfikowany → zamknięty (lub odrzucony / ponownie otwarty).

## Elementy zgłoszenia błędu

| Pole | Opis | Przykład |
|---|---|---|
| **ID** | nadawany automatycznie | SKLEP-142, Bug 1873 |
| **Tytuł** | krótko: *co*, *gdzie*, *kiedy* | „Koszyk: suma nie uwzględnia kodu rabatowego po zmianie ilości” |
| **Opis** | kontekst, jeśli potrzebny | |
| **Kroki reprodukcji** | ponumerowane, od czystego stanu | 1. Zaloguj się jako klient. 2. Dodaj produkt A (100 zł). 3. Wpisz kod RABAT10. 4. Zmień ilość na 2. |
| **Oczekiwany wynik** | co powinno się stać (zgodnie z wymaganiami) | Suma: 180 zł |
| **Rzeczywisty wynik** | co się stało | Suma: 200 zł, rabat znika |
| **Środowisko** | wersja aplikacji, system, przeglądarka/urządzenie, środowisko (test/staging) | v1.4.2, Windows 11, Chrome 125, staging |
| **Ważność (severity)** | wpływ na system | poważny |
| **Priorytet (priority)** | pilność naprawy | wysoki |
| **Załączniki** | zrzut ekranu, nagranie, logi, plik z danymi | `koszyk.png`, log z konsoli |
| **Powtarzalność** | zawsze / czasami / raz | zawsze |
| **Komponent, wersja** | moduł, w którym wystąpił; wersja, w której wykryto | Koszyk |
| **Zgłaszający, przypisany** | kto znalazł, kto naprawia | |

### Dobre i złe zgłoszenie

| Źle | Dobrze |
|---|---|
| „Nie działa logowanie!!!” | „Logowanie: błąd 500 przy haśle zawierającym znak `&`” |
| „coś się psuje w koszyku” | kroki 1–4, oczekiwane 180 zł, rzeczywiste 200 zł |
| brak informacji o przeglądarce | Chrome 125, Windows 11, wersja 1.4.2 |
| kilka błędów w jednym zgłoszeniu | **jeden błąd = jedno zgłoszenie** |
| opinia („brzydki przycisk”) | odwołanie do wymagania lub makiety |

Przed zgłoszeniem: sprawdź, czy błąd **nie został już zgłoszony** (duplikaty), i czy da się go **odtworzyć**.

## Ważność a priorytet

| Ważność (severity) — *jak poważny skutek* | Przykład |
|---|---|
| **krytyczna (blocker/critical)** | awaria systemu, utrata danych, brak możliwości zalogowania, luka bezpieczeństwa |
| **poważna (major)** | ważna funkcja nie działa, brak obejścia |
| **średnia (minor)** | funkcja działa częściowo, jest obejście |
| **niska (trivial)** | literówka, drobny problem wyglądu |

**Priorytet** — *jak szybko naprawić* — ustala zwykle kierownik projektu/Product Owner. Nie zawsze zgadza się z ważnością:
- literówka w **nazwie firmy na stronie głównej** — niska ważność, **wysoki priorytet**,
- awaria rzadko używanego raportu dla jednego użytkownika — wysoka ważność, niższy priorytet.

## Cykl życia błędu

```text
Nowy → Przypisany → W trakcie naprawy → Naprawiony → Do weryfikacji → Zamknięty
  │                                                        │
  ├─→ Odrzucony (nie jest błędem / zgodne z wymaganiami)   └─→ Ponownie otwarty (poprawka nie działa)
  ├─→ Duplikat
  ├─→ Nie da się odtworzyć
  └─→ Odroczony (naprawa w późniejszej wersji)
```

Po naprawie **tester weryfikuje** poprawkę (test potwierdzający) i wykonuje **testy regresyjne** w okolicy zmiany.

## Jira

- typ zgłoszenia **Bug** (obok Story, Task, Epic),
- pola: Summary (tytuł), Description (z szablonem kroków), Priority, Severity (pole własne), Environment, Affects Version, Fix Version, Component, Assignee, Labels, załączniki,
- **workflow** — konfigurowalne statusy (To Do → In Progress → In Review → Done),
- tablice Scrum/Kanban, **filtry JQL** (`project = SKLEP AND type = Bug AND status != Done ORDER BY priority DESC`),
- powiązanie z commitami i pull requestami (klucz `SKLEP-142` w opisie commita),
- **dashboardy**: liczba otwartych błędów, czas naprawy.

## Bugzilla

Darmowy, otwartoźródłowy system (Mozilla). Zgłoszenie (*bug*) ma: Product, Component, Version, Platform, OS, **Severity**, **Priority** (P1–P5), Status (UNCONFIRMED → CONFIRMED → IN_PROGRESS → RESOLVED → VERIFIED), **Resolution** (FIXED, INVALID, WONTFIX, DUPLICATE, WORKSFORME), komentarze i załączniki, zaawansowane wyszukiwanie i raporty.

## Inne narzędzia

| Narzędzie | Cechy |
|---|---|
| **GitHub Issues** | zintegrowane z repozytorium, etykiety, szablony zgłoszeń, zamykanie przez commit `Fixes #12` |
| **GitLab Issues** | podobnie, z tablicami |
| **Azure DevOps Boards** | środowisko Microsoft, powiązanie z Azure Pipelines |
| **Redmine, MantisBT, YouTrack** | samodzielnie hostowane lub chmurowe |
| **TestRail, Xray, Zephyr** | zarządzanie przypadkami i wynikami testów, powiązanie z błędami |
| **Sentry, Crashlytics** | automatyczne raporty awarii z działającej aplikacji |

## Raport z testów

Po cyklu testów przygotowuje się **raport podsumowujący**:

| Sekcja | Zawartość |
|---|---|
| zakres | co testowano, wersja, środowisko, okres |
| statystyki | liczba przypadków: wykonane / zaliczone / niezaliczone / zablokowane |
| błędy | liczba znalezionych, według ważności; otwarte krytyczne |
| pokrycie | wymagania pokryte testami |
| ryzyka | co nie zostało przetestowane i dlaczego |
| rekomendacja | czy wersja nadaje się do wydania (spełnione kryteria zakończenia) |

Przykład: „Wykonano 120 z 125 przypadków (96%), zaliczono 112. Znaleziono 14 błędów (1 krytyczny — naprawiony i zweryfikowany, 3 poważne — 2 naprawione). Rekomendacja: wydanie po naprawie SKLEP-151.”

## Na egzaminie

- Zgłoszenie: **tytuł, kroki reprodukcji, oczekiwany i rzeczywisty wynik, środowisko, ważność, priorytet, załączniki**.
- Jeden błąd = jedno zgłoszenie; najpierw szukaj duplikatów.
- Ważność = skutek, priorytet = pilność — mogą się różnić.
- Cykl życia: nowy → przypisany → naprawiony → zweryfikowany → zamknięty (lub odrzucony, ponownie otwarty).
- Narzędzia: **Jira**, **Bugzilla**, GitHub Issues, Azure DevOps.

## Sprawdź się

1. Wymień pięć elementów dobrego zgłoszenia błędu.
2. Podaj przykład błędu o niskiej ważności, ale wysokim priorytecie.
3. Co oznacza status „ponownie otwarty”?
4. Popraw zgłoszenie „Formularz kontaktowy nie działa”.
5. Czym różni się zgłoszenie błędu od raportu z testów?

**Odpowiedzi:** 1. Np. tytuł, kroki reprodukcji, oczekiwany wynik, rzeczywisty wynik, środowisko (oraz ważność, priorytet, zrzut ekranu). 2. Np. literówka w nazwie firmy lub cenie na stronie głównej. 3. Że poprawka nie usunęła błędu (lub błąd wrócił) i zgłoszenie wraca do naprawy. 4. Np. „Kontakt: po kliknięciu »Wyślij« z poprawnymi danymi pojawia się błąd 500” + kroki (otwórz /kontakt, wpisz dane, kliknij Wyślij), oczekiwany wynik (komunikat „Wysłano”), rzeczywisty (błąd 500), środowisko (wersja, przeglądarka), zrzut ekranu. 5. Zgłoszenie opisuje jeden konkretny defekt; raport podsumowuje cały cykl testów (statystyki, błędy, ryzyka, rekomendację).
