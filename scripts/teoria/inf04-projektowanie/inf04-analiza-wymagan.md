**W skrócie:** **analiza wymagań** odpowiada na pytanie, *co* system ma robić i *pod jakimi warunkami*, zanim ktokolwiek zacznie pisać kod. Wymagania dzieli się na **funkcjonalne** (co system robi: „użytkownik może dodać produkt do koszyka”) i **niefunkcjonalne** (jak dobrze: wydajność, bezpieczeństwo, dostępność, użyteczność). Na ich podstawie projektuje się **interfejs użytkownika** — od szkicu (wireframe) przez makietę (mockup) do prototypu — zgodnie z zasadami użyteczności (UX) i dostępności.

## Rodzaje wymagań

| Rodzaj | Opisuje | Przykłady |
|---|---|---|
| **Funkcjonalne** | **co** system ma robić | rejestracja i logowanie; wyszukiwanie produktów po nazwie; wygenerowanie faktury PDF; wysłanie e-maila z potwierdzeniem |
| **Niefunkcjonalne** | **jak** ma działać, jakie ma cechy | strona ładuje się w mniej niż 2 s; obsługa 1000 użytkowników jednocześnie; hasła przechowywane jako skróty; zgodność z WCAG; działa w Chrome, Firefox i Edge |
| **Ograniczenia** | narzucone warunki | technologia (.NET 8), budżet, termin, przepisy (RODO) |

Kategorie wymagań niefunkcjonalnych: **wydajność**, **skalowalność**, **bezpieczeństwo**, **niezawodność / dostępność** (np. 99,9% czasu działania), **użyteczność**, **przenośność** (systemy, urządzenia), **łatwość utrzymania**, **zgodność z prawem**.

## Jak zbierać wymagania

| Technika | Opis |
|---|---|
| **Wywiad** z klientem | rozmowa, pytania otwarte i doprecyzowujące |
| **Ankieta** | gdy przyszłych użytkowników jest wielu |
| **Warsztaty** | wspólna sesja klienta, użytkowników i zespołu |
| **Obserwacja** | jak pracownicy wykonują zadania dziś |
| **Analiza dokumentów** | formularze, regulaminy, istniejące systemy |
| **Prototyp** | klient ocenia makietę i doprecyzowuje oczekiwania |

## Jak zapisywać wymagania

**Historyjka użytkownika (user story)** — format zwinny:

> Jako **klient sklepu** chcę **filtrować produkty po cenie**, aby **szybko znaleźć coś w moim budżecie**.

Do każdej historyjki dopisuje się **kryteria akceptacji** — warunki, które muszą być spełnione:
- filtr ma pola „od” i „do”,
- puste pole oznacza brak ograniczenia,
- wynik odświeża się bez przeładowania strony.

**Przypadek użycia (use case)** — opis interakcji aktora z systemem: aktor, warunki wstępne, scenariusz główny (kroki), scenariusze alternatywne (błędy), warunki końcowe. Ilustruje się go **diagramem przypadków użycia UML** (aktorzy jako ludziki, przypadki jako elipsy).

Dobre wymaganie jest: **jednoznaczne**, **mierzalne / testowalne** („szybko” — źle; „w czasie poniżej 2 s” — dobrze), **kompletne**, **spójne** z innymi, **wykonalne**, **opatrzone priorytetem**.

### Priorytety — metoda MoSCoW

| Kategoria | Znaczenie |
|---|---|
| **M**ust have | musi być, bez tego system nie ma sensu |
| **S**hould have | ważne, ale można chwilę bez tego |
| **C**ould have | miłe dodatki, jeśli starczy czasu |
| **W**on't have (this time) | świadomie odłożone |

## Dokument specyfikacji wymagań (SRS) — typowa zawartość

1. Cel i zakres systemu.
2. Słownik pojęć.
3. Opis użytkowników i ich ról.
4. Wymagania funkcjonalne (ponumerowane, np. WF-01).
5. Wymagania niefunkcjonalne (WN-01…).
6. Ograniczenia i założenia.
7. Makiety interfejsu.

## Projektowanie interfejsu użytkownika

| Etap | Co powstaje | Narzędzia |
|---|---|---|
| **Szkic / wireframe** | układ elementów w szarych prostokątach, bez kolorów | kartka, Balsamiq, Figma |
| **Makieta (mockup)** | wygląd: kolory, czcionki, ikony | Figma, Adobe XD, Penpot |
| **Prototyp** | klikalna makieta z przejściami między ekranami | Figma, Axure |

### Zasady dobrego interfejsu (heurystyki Nielsena — wybór)

1. **Widoczność stanu systemu** — użytkownik wie, co się dzieje (wskaźnik ładowania, komunikat „Zapisano”).
2. **Zgodność ze światem rzeczywistym** — język użytkownika, nie programisty.
3. **Kontrola i swoboda** — przycisk „Cofnij”, „Anuluj”.
4. **Spójność i standardy** — te same elementy wyglądają i działają tak samo na każdym ekranie.
5. **Zapobieganie błędom** — walidacja, potwierdzenie przed usunięciem, wyłączanie niedostępnych przycisków.
6. **Rozpoznawanie zamiast przypominania** — opcje widoczne, a nie do zapamiętania.
7. **Estetyka i minimalizm** — tylko potrzebne informacje.
8. **Pomoc w naprawie błędów** — komunikat mówi, co poszło nie tak i jak to naprawić („Hasło musi mieć min. 8 znaków”, a nie „Błąd 0x80”).

### Dostępność (WCAG)

- wystarczający **kontrast** tekstu (min. 4,5 : 1),
- obsługa **klawiaturą** (Tab, Enter, widoczny fokus),
- **etykiety** pól formularza i teksty alternatywne obrazów,
- informacja nie tylko kolorem (np. błąd: czerwona ramka **i** komunikat),
- skalowalny tekst, czytelna czcionka.

### Responsywność i platformy

Interfejs projektuje się pod urządzenia docelowe: na telefonie większe elementy dotykowe (min. ok. 44–48 px), menu „hamburger”, jedna kolumna; na komputerze więcej informacji naraz. Podejście **mobile first** zaczyna od najmniejszego ekranu.

## Na egzaminie

- Funkcjonalne = **co** robi system; niefunkcjonalne = **jak** (wydajność, bezpieczeństwo, użyteczność).
- Wymaganie ma być mierzalne i testowalne.
- Historyjka: „Jako … chcę …, aby …” + kryteria akceptacji.
- Wireframe → mockup → prototyp.

## Sprawdź się

1. Czy „Aplikacja ma działać szybko” to dobrze sformułowane wymaganie? Jak je poprawić?
2. Zaklasyfikuj: a) „System wysyła SMS z kodem odbioru”, b) „Dane osobowe są szyfrowane”, c) „Użytkownik może zmienić hasło”.
3. Zapisz historyjkę użytkownika dla funkcji „przypomnienie hasła”.
4. Czym różni się wireframe od mockupu?
5. Podaj dwie zasady dostępności interfejsu.

**Odpowiedzi:** 1. Nie — nie da się go zmierzyć. Lepiej: „Lista produktów wyświetla się w czasie poniżej 2 sekund przy 500 użytkownikach jednocześnie”. 2. a) funkcjonalne, b) niefunkcjonalne (bezpieczeństwo), c) funkcjonalne. 3. Np. „Jako zarejestrowany użytkownik chcę otrzymać link do zmiany hasła na e-mail, aby odzyskać dostęp do konta, gdy zapomnę hasła”. 4. Wireframe pokazuje sam układ elementów (szare bloki), mockup — docelowy wygląd z kolorami, czcionkami i grafiką. 5. Np. odpowiedni kontrast tekstu, pełna obsługa klawiaturą, etykiety przy polach formularza.
