**W skrócie:** narzędzia do zarządzania projektem pomagają zaplanować pracę, podzielić ją na zadania, przypisać osoby i śledzić postęp. **Jira** to rozbudowane narzędzie dla zespołów programistycznych (backlog, sprinty, zgłoszenia błędów, raporty), **Trello** — prosta tablica **Kanban** z kartami przesuwanymi między listami, a **diagram Gantta** pokazuje zadania jako paski na osi czasu wraz z zależnościami i **ścieżką krytyczną**. Do tego dochodzi repozytorium kodu (Git) i komunikator zespołu.

## Po co zarządzanie projektem

Każdy projekt ma trzy powiązane ograniczenia — **trójkąt projektu**: **zakres** (co robimy), **czas** (termin), **koszt** (budżet). Zmiana jednego wpływa na pozostałe; w środku jest **jakość**. Narzędzia pomagają te ograniczenia widzieć i kontrolować.

Podstawowe pojęcia:
- **zadanie** — konkretna praca do wykonania, z osobą odpowiedzialną i terminem,
- **kamień milowy** (milestone) — ważny punkt kontrolny o zerowym czasie trwania (np. „wersja beta gotowa”),
- **zależność** — zadanie B nie może się zacząć, zanim nie skończy się A,
- **WBS** (Work Breakdown Structure) — hierarchiczny podział projektu na coraz mniejsze części.

## Trello

Tablica (board) → listy (kolumny) → karty (zadania).

```text
| Do zrobienia      | W toku          | Do sprawdzenia | Gotowe        |
|-------------------|-----------------|----------------|---------------|
| [Formularz login] | [Baza danych]   | [Makieta UI]   | [Repozytorium]|
| [Testy API]       |                 |                |               |
```

Karta może mieć: opis, **osoby przypisane**, **etykiety** (kolory: błąd, funkcja, pilne), **termin**, **listę kontrolną** (checklistę), załączniki, komentarze. Kartę przeciąga się między listami, gdy zmienia się jej stan.

Zalety: bardzo prosty start, wizualny przegląd pracy, darmowy plan. Wady: słabe raportowanie, brak wbudowanego planowania sprintów i zależności (rozszerzenia „Power-Ups” to częściowo uzupełniają).

**Kanban** — metoda stojąca za tą tablicą:
- wizualizacja przepływu pracy,
- **limity WIP** (work in progress) — np. maks. 3 karty w kolumnie „W toku”, żeby kończyć zadania zamiast zaczynać nowe,
- ciągły przepływ bez sztywnych iteracji.

## Jira

Narzędzie firmy Atlassian, standard w firmach programistycznych.

| Element | Opis |
|---|---|
| **Projekt** | zbiór zgłoszeń jednego produktu |
| **Zgłoszenie (issue)** | jednostka pracy, ma klucz, np. `SKLEP-42` |
| Typy zgłoszeń | **Epic** (duży obszar), **Story** (historyjka użytkownika), **Task** (zadanie), **Bug** (błąd), **Sub-task** (podzadanie) |
| **Backlog** | uporządkowana lista zgłoszeń do zrobienia |
| **Sprint** | iteracja (np. 2 tygodnie) z wybranymi zgłoszeniami |
| **Tablica** | Scrum lub Kanban, kolumny odpowiadają statusom |
| **Workflow** | ścieżka statusów: To Do → In Progress → In Review → Done |
| **Story points** | szacunek pracochłonności (np. ciąg Fibonacciego 1, 2, 3, 5, 8, 13) |
| **Raporty** | burndown chart (ile pracy zostało w sprincie), velocity (tempo zespołu) |

Zgłoszenie błędu w Jirze zawiera: tytuł, kroki reprodukcji, oczekiwany i faktyczny wynik, środowisko, priorytet, zrzut ekranu, osobę przypisaną. Jira integruje się z repozytorium — commit z kluczem `SKLEP-42` w opisie podpina się pod zgłoszenie.

Inne podobne narzędzia: **Azure DevOps Boards**, **GitHub Projects / Issues**, **YouTrack**, **Asana**, **ClickUp**, **Redmine**.

## Diagram Gantta

Wykres, na którym:
- w **wierszach** są zadania,
- **oś pozioma** to czas (dni, tygodnie),
- każde zadanie to **pasek** od daty rozpoczęcia do zakończenia,
- **strzałki** pokazują zależności,
- **romby** oznaczają kamienie milowe,
- wypełnienie paska pokazuje postęp w procentach.

```text
Zadanie               | T1 | T2 | T3 | T4 | T5 | T6 |
Analiza wymagań       |████|    |    |    |    |    |
Projekt bazy danych   |    |████|    |    |    |    |
Projekt interfejsu    |    |████|████|    |    |    |
Backend (API)         |    |    |████|████|    |    |
Frontend              |    |    |    |████|████|    |
Testy                 |    |    |    |    |    |████|
Wdrożenie             |    |    |    |    |    |   ◆|
```

### Rodzaje zależności

| Zależność | Znaczenie | Przykład |
|---|---|---|
| **zakończenie–rozpoczęcie (FS)** | B zaczyna się po zakończeniu A — najczęstsza | testy po implementacji |
| rozpoczęcie–rozpoczęcie (SS) | B zaczyna się razem z A | dokumentacja razem z kodowaniem |
| zakończenie–zakończenie (FF) | B kończy się razem z A | |
| rozpoczęcie–zakończenie (SF) | rzadka | |

### Ścieżka krytyczna

Najdłuższy ciąg zależnych zadań od początku do końca projektu. Wyznacza **minimalny czas trwania projektu**. Zadania na ścieżce krytycznej **nie mają zapasu** — opóźnienie któregokolwiek opóźnia cały projekt. Zadania poza nią mają **zapas czasu (luz)**.

Przykład: A (3 dni) → B (5 dni) → D (2 dni) oraz A → C (2 dni) → D. Ścieżka A–B–D trwa 10 dni, A–C–D — 7 dni. Krytyczna jest **A–B–D**, a zadanie C ma 3 dni zapasu.

Narzędzia: **MS Project**, **GanttProject** (darmowy), **ProjectLibre**, widok osi czasu w Jirze, arkusz kalkulacyjny.

## Porównanie

| Narzędzie | Mocna strona | Dla kogo |
|---|---|---|
| Trello | prostota, szybki start, Kanban | małe zespoły, projekty szkolne |
| Jira | Scrum, śledzenie błędów, raporty, integracje | zespoły programistyczne |
| Diagram Gantta | harmonogram, zależności, terminy, ścieżka krytyczna | kierownik projektu, klient, projekty z ustalonym terminem |

## Na egzaminie

- Trello: tablica → listy → karty; metoda Kanban, limity WIP.
- Jira: zgłoszenia (Epic, Story, Task, Bug), backlog, sprinty, workflow statusów.
- Gantt: paski zadań na osi czasu, zależności, kamienie milowe.
- Ścieżka krytyczna: najdłuższy ciąg zależnych zadań; jej opóźnienie opóźnia projekt.

## Sprawdź się

1. Co oznacza romb na diagramie Gantta?
2. Projekt: A (2 dni) → B (4 dni) → D (1 dzień) oraz A → C (5 dni) → D. Która ścieżka jest krytyczna i ile trwa projekt?
3. Jakie typy zgłoszeń występują w Jirze?
4. Po co w metodzie Kanban stosuje się limity WIP?
5. Jakie informacje powinno zawierać zgłoszenie błędu?

**Odpowiedzi:** 1. Kamień milowy. 2. A–C–D, 8 dni (A–B–D trwa 7 dni, więc B ma 1 dzień zapasu). 3. Epic, Story, Task, Bug, Sub-task. 4. Żeby zespół kończył rozpoczęte zadania zamiast zaczynać nowe i żeby widać było wąskie gardła. 5. Tytuł, kroki odtworzenia, oczekiwany i faktyczny wynik, środowisko (system, przeglądarka, wersja), priorytet, zrzut ekranu.
