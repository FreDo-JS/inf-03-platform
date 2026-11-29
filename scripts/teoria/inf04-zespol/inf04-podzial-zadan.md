**W skrócie:** planowanie pracy zespołu zaczyna się od **podziału projektu na mniejsze części** (WBS — struktura podziału pracy, historyjki → zadania), **oszacowania** ich pracochłonności i **ustalenia zależności**. Zadania przydziela się, biorąc pod uwagę **umiejętności, dostępność i rozwój** członków zespołu, z jasną **odpowiedzialnością** (jedna osoba odpowiada za zadanie — macierz **RACI**). Postęp śledzi się na tablicy zadań i harmonogramie, a współpracę ułatwiają wspólne zasady: przegląd kodu, standardy, komunikacja i reagowanie na blokady.

## Etapy planowania

1. **Cel i zakres** — co ma powstać (wymagania, priorytety, MVP).
2. **Dekompozycja** — podział na moduły, funkcje, zadania.
3. **Szacowanie** — ile pracy wymaga każde zadanie.
4. **Zależności** — co musi być gotowe wcześniej.
5. **Przydział** — kto co robi.
6. **Harmonogram** — kiedy (sprinty, kamienie milowe, diagram Gantta).
7. **Śledzenie i korekta** — tablica zadań, codzienna synchronizacja, aktualizacja planu.

## Dekompozycja pracy

**WBS (Work Breakdown Structure)** — hierarchiczny podział projektu:

```text
Sklep internetowy
├── 1. Katalog produktów
│   ├── 1.1 Model danych i API produktów
│   ├── 1.2 Lista produktów z filtrami (frontend)
│   └── 1.3 Karta produktu
├── 2. Koszyk i zamówienia
│   ├── 2.1 API koszyka
│   ├── 2.2 Widok koszyka
│   └── 2.3 Formularz zamówienia i walidacja
├── 3. Konta użytkowników
│   ├── 3.1 Rejestracja i logowanie (API)
│   └── 3.2 Formularze logowania i rejestracji
└── 4. Testy i wdrożenie
    ├── 4.1 Testy jednostkowe i integracyjne
    ├── 4.2 Testy akceptacyjne z klientem
    └── 4.3 Dokumentacja i wdrożenie
```

W podejściu zwinnym: **epik** (duży obszar) → **historyjki użytkownika** → **zadania** techniczne.

Dobre zadanie:
- ma **jasny wynik** („endpoint `POST /api/zamowienia` z walidacją i testami”), a nie „praca nad zamówieniami”,
- jest **małe** — do 1–2 dni pracy (duże dzieli się dalej),
- ma **kryteria ukończenia**,
- jest **niezależne** na tyle, na ile to możliwe.

Podział **pionowy** (cała funkcja: baza + API + interfejs — szybko daje działający efekt) jest zwykle lepszy niż **poziomy** (najpierw cała baza, potem całe API, potem cały interfejs — długo nic nie działa).

## Szacowanie

| Metoda | Opis |
|---|---|
| **story points + planning poker** | względna wielkość zadań, głosowanie zespołu |
| **rozmiary koszulek** (T-shirt sizing) | XS, S, M, L, XL — szybkie szacowanie dużych elementów |
| **godziny / dni** | dla małych, dobrze znanych zadań |
| **szacowanie trzypunktowe (PERT)** | optymistyczne O, najbardziej prawdopodobne M, pesymistyczne P: (O + 4M + P) / 6 |
| **na podstawie historii** | ile podobne zadania zajęły wcześniej (velocity) |

Pamiętaj o **buforze** na niespodzianki, testy, przegląd kodu, spotkania i poprawki — programiści systematycznie **niedoszacowują**. Szacuje osoba lub zespół, który wykona pracę.

## Przydział zadań

Kryteria:
- **kompetencje** — kto ma potrzebną wiedzę (frontend, backend, bazy, testy),
- **dostępność** i obciążenie — równomierny podział, bez przeciążania jednej osoby,
- **rozwój** — możliwość nauki nowych rzeczy (z mentorem),
- **zależności** — kto czeka na czyje wyniki,
- **ograniczenie „wąskich gardeł”** — wiedza nie powinna być tylko u jednej osoby (*bus factor*).

W Scrumie zespół **sam** wybiera zadania ze Sprint Backlogu (samoorganizacja), zamiast otrzymywać je od kierownika.

### Macierz RACI

Określa role przy każdym zadaniu:

| Litera | Rola |
|---|---|
| **R** — Responsible | **wykonuje** zadanie |
| **A** — Accountable | **odpowiada** za wynik i zatwierdza (dokładnie **jedna** osoba) |
| **C** — Consulted | jest **konsultowany** (opinia przed decyzją) |
| **I** — Informed | jest **informowany** o postępie/wyniku |

| Zadanie | Ania (backend) | Bartek (frontend) | Celina (tester) | Kierownik / PO |
|---|---|---|---|---|
| API zamówień | R, A | C | C | I |
| Widok koszyka | C | R, A | C | I |
| Plan testów | I | I | R | A |
| Wybór bramki płatności | C | C | I | A, R |

## Zależności i harmonogram

- zależności zapisuje się w narzędziu (Jira: „blokuje / jest blokowane przez”) lub na **diagramie Gantta**,
- **ścieżka krytyczna** — najdłuższy ciąg zależnych zadań; jej opóźnienie opóźnia cały projekt,
- prace niezależne wykonuje się **równolegle**,
- **umowa interfejsu** (np. ustalony format JSON API) pozwala frontendowi i backendowi pracować jednocześnie — frontend korzysta z atrapy, zanim API będzie gotowe.

## Śledzenie postępu

| Narzędzie | Do czego |
|---|---|
| **tablica Kanban/Scrum** (Jira, Trello, GitHub Projects, Azure Boards) | stan zadań: Do zrobienia → W toku → Przegląd → Gotowe |
| **daily stand-up** | codzienna synchronizacja, zgłaszanie blokad |
| **burndown chart** | czy zdążymy w sprincie |
| **diagram Gantta** | harmonogram i terminy dla klienta |
| **repozytorium i pull requesty** | faktyczny postęp kodu |

Sygnały ostrzegawcze: zadanie długo „w toku”, wiele zadań rozpoczętych naraz przez jedną osobę, rosnąca liczba błędów, ciche osoby na daily, praca w nadgodzinach.

## Zasady współpracy w zespole

- **wspólne standardy**: styl kodu, konwencje nazw, struktura projektu, komunikaty commitów, Definition of Done,
- **przegląd kodu** — każda zmiana oglądana przez drugą osobę (jakość + dzielenie się wiedzą),
- **programowanie w parach** przy trudnych zadaniach i wdrażaniu nowych osób,
- **dokumentacja** decyzji (README, wiki),
- **kanały komunikacji**: komunikator do szybkich pytań, zgłoszenia w Jirze, spotkania tylko z celem i notatką,
- **zgłaszanie problemów wcześnie** — blokada zgłoszona po godzinie, a nie po tygodniu,
- **szacunek i konstruktywna krytyka** (krytykujemy kod, nie ludzi),
- rozwiązywanie konfliktów rozmową, z mediacją lidera w razie potrzeby.

## Role w zespole programistycznym (przykład)

| Rola | Zadania |
|---|---|
| kierownik projektu / Product Owner | priorytety, kontakt z klientem, harmonogram, budżet |
| analityk biznesowy | wymagania, przypadki użycia |
| projektant UX/UI | makiety, prototypy, testy użyteczności |
| programista frontend / backend / mobile | implementacja |
| tester (QA) | plan testów, testy ręczne i automatyczne, zgłoszenia błędów |
| DevOps | CI/CD, środowiska, wdrożenia, monitoring |
| architekt / lider techniczny | decyzje techniczne, przegląd kodu, standardy |

W małym zespole jedna osoba pełni kilka ról.

## Na egzaminie

- Planowanie: zakres → **dekompozycja (WBS)** → szacowanie → zależności → przydział → harmonogram → śledzenie.
- Zadania małe, z jasnym wynikiem i kryteriami ukończenia; podział pionowy funkcji.
- Przydział według kompetencji, obciążenia i rozwoju; w Scrumie zespół sam wybiera zadania.
- **RACI**: Responsible, Accountable (jedna osoba), Consulted, Informed.
- Postęp: tablica zadań, daily, burndown, diagram Gantta.

## Sprawdź się

1. Co oznacza skrót WBS i do czego służy?
2. Dlaczego zadanie „Zrobić backend sklepu” jest źle zdefiniowane?
3. Co oznaczają litery R i A w macierzy RACI i ile osób może mieć rolę A przy jednym zadaniu?
4. Oblicz szacunek PERT dla zadania: optymistycznie 2 dni, najbardziej prawdopodobnie 4 dni, pesymistycznie 12 dni.
5. Jak frontend może pracować równolegle z backendem, zanim API będzie gotowe?

**Odpowiedzi:** 1. Work Breakdown Structure — hierarchiczny podział projektu na coraz mniejsze części, ułatwiający szacowanie, przydział i śledzenie pracy. 2. Jest zbyt duże i niekonkretne — brak jasnego wyniku i kryteriów ukończenia; trzeba je podzielić na małe zadania (np. „API produktów z filtrowaniem i testami”). 3. R (Responsible) — wykonuje zadanie, A (Accountable) — odpowiada za wynik i zatwierdza; rolę A ma dokładnie jedna osoba. 4. (2 + 4·4 + 12) / 6 = 30 / 6 = 5 dni. 5. Zespół ustala kontrakt API (adresy, format JSON), a frontend korzysta z atrapy (mock) zwracającej dane w tym formacie.
