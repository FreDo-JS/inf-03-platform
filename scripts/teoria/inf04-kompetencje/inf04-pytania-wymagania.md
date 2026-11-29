**W skrócie:** klient rzadko potrafi od razu opisać, czego potrzebuje — mówi o **rozwiązaniach** („chcę aplikację”), a nie o **problemach** i **celach**. Zadaniem programisty jest zadawać **trafne pytania**: najpierw **otwarte** (o cel, użytkowników, obecny proces), potem **doprecyzowujące** (liczby, wyjątki, warunki brzegowe), a na końcu **zamknięte** (potwierdzenie decyzji). Pomocne techniki: **5× dlaczego**, pytania „**co się stanie, gdy…**”, **przykłady i scenariusze**, makiety. Wynikiem jest lista wymagań — mierzalnych, z priorytetami — potwierdzona przez klienta.

## Rodzaje pytań

| Rodzaj | Cel | Przykłady |
|---|---|---|
| **otwarte** | poznanie kontekstu, zachęcenie do opowiadania | „Jak dziś wygląda przyjmowanie zamówień?”, „Co jest największym problemem?”, „Kto będzie korzystał z systemu?” |
| **doprecyzowujące (szczegółowe)** | konkretyzacja | „Ile zamówień dziennie przyjmujecie?”, „Co dokładnie znaczy »szybko«?” |
| **zamknięte** | potwierdzenie, decyzja | „Czy klient musi zakładać konto?”, „Czy wystarczy wersja na Androida?” |
| **hipotetyczne** | wyjątki i przypadki brzegowe | „Co ma się stać, gdy klient anuluje zamówienie po wysyłce?” |
| **alternatywne** | wybór między opcjami | „Wolą państwo płatność z góry czy przy odbiorze — czy obie?” |
| **priorytetyzujące** | ustalenie, co najważniejsze | „Gdyby na start dało się zrobić tylko trzy funkcje — które?” |
| **pytania o miarę sukcesu** | jak ocenić efekt | „Po czym poznamy, że system się sprawdził?” |

**Unikaj pytań sugerujących** („Na pewno chcecie logowanie przez Facebooka, prawda?”) i **podwójnych** („Czy raport ma być tygodniowy i w PDF?” — dwa pytania w jednym).

Kolejność: **lejek pytań** — od ogólnych (otwartych) do szczegółowych (zamkniętych).

## Obszary, o które trzeba zapytać

| Obszar | Przykładowe pytania |
|---|---|
| **cel i problem** | Jaki problem rozwiązujemy? Dlaczego teraz? Co się stanie, jeśli systemu nie będzie? |
| **użytkownicy** | Kto będzie korzystał (klienci, pracownicy, administrator)? Ilu ich jest? Jakie mają umiejętności i urządzenia? |
| **obecny proces** | Jak to wygląda dziś (Excel, papier, telefon)? Co działa dobrze, a co źle? |
| **funkcje** | Co użytkownik ma móc zrobić? Jakie dane wprowadza, a jakie otrzymuje? |
| **dane** | Jakie dane przechowujemy? Skąd pochodzą (import z istniejącego systemu)? Jak długo je trzymamy? Dane osobowe (RODO)? |
| **reguły biznesowe** | Jak liczona jest cena, rabat, termin? Kto zatwierdza? Jakie są wyjątki? |
| **integracje** | Z jakimi systemami współpracujemy (płatności, księgowość, poczta, SMS)? |
| **wymagania niefunkcjonalne** | Ilu użytkowników naraz? Jak szybko ma działać? Dostępność 24/7? Bezpieczeństwo? Języki? Dostępność dla osób z niepełnosprawnościami? |
| **platformy** | Web, Android, iOS, Windows? Jakie przeglądarki? Praca offline? |
| **ograniczenia** | Budżet, termin, technologie narzucone przez firmę, przepisy |
| **odbiór** | Kto zatwierdza wersje? Jak będziemy testować? Kto szkoli użytkowników i utrzymuje system? |
| **priorytety** | Co musi być w pierwszej wersji (MVP), a co może poczekać? |

## Techniki wydobywania wymagań

### 5× dlaczego

Dopytywanie o przyczynę prowadzi od rozwiązania podanego przez klienta do prawdziwej potrzeby.

```text
Klient: Potrzebujemy eksportu wszystkich zamówień do Excela.
— Dlaczego?             — Bo co tydzień robimy zestawienie.
— Do czego służy?       — Kierownik sprawdza, które produkty się kończą.
— Dlaczego to ważne?    — Bo zamawiamy towar za późno i tracimy klientów.
Prawdziwa potrzeba: informacja o niskich stanach magazynowych.
Lepsze rozwiązanie: automatyczne powiadomienie o produktach poniżej progu (+ ewentualnie eksport).
```

### Scenariusze i przykłady

„Proszę opisać krok po kroku, co robi recepcjonistka, gdy klient dzwoni, żeby przełożyć wizytę.” Konkretny przykład ujawnia szczegóły, których nikt nie wymieniłby przy pytaniu ogólnym.

### Pytania o wyjątki („co jeśli…”)

- „Co jeśli dwie osoby zarezerwują ten sam termin jednocześnie?”
- „Co jeśli klient poda błędny adres e-mail?”
- „Co jeśli produkt zmieni cenę, gdy jest w koszyku?”
- „Co jeśli nie ma internetu?”

### Prototyp i makieta

Pokazanie szkicu ekranu wywołuje konkretne uwagi („tu brakuje numeru telefonu”, „ta lista jest za długa”) — ludzie łatwiej oceniają coś, co widzą.

### Obserwacja i analiza dokumentów

Obejrzenie, jak pracownicy faktycznie wykonują zadanie, i analiza formularzy, raportów, regulaminów.

## Precyzowanie niejasnych sformułowań

| Klient mówi | Dopytaj |
|---|---|
| „szybko” | „W ile sekund ma się wczytać lista? Przy ilu użytkownikach?” |
| „prosto” / „intuicyjnie” | „Kto będzie korzystał? Czy ktoś ma to zrobić bez szkolenia?” |
| „wszystkie dane” | „Które dokładnie pola? Za jaki okres?” |
| „jak w aplikacji X” | „Co konkretnie podoba się panu w X — wygląd, sposób zamawiania?” |
| „bezpiecznie” | „Jakie dane są wrażliwe? Kto może je oglądać? Czy potrzebne jest logowanie dwuetapowe?” |
| „raport” | „Jakie kolumny, sumy, filtry? Jak często? W jakim formacie? Kto go czyta?” |

Wymaganie po doprecyzowaniu musi być **mierzalne i testowalne**.

## Przebieg spotkania z klientem

1. **Przygotowanie**: poznaj branżę i firmę, przygotuj listę pytań, ustal cel spotkania.
2. **Otwarcie**: przedstawienie, cel i czas spotkania, zgoda na notatki/nagranie.
3. **Pytania otwarte** o cele, użytkowników, obecny proces.
4. **Pytania szczegółowe**, przykłady, wyjątki.
5. **Parafraza i podsumowanie** ustaleń.
6. **Ustalenie priorytetów** (MoSCoW: must / should / could / won't).
7. **Następne kroki**: kto, co, do kiedy (makieta, wycena, kolejne spotkanie).
8. **Notatka** z ustaleniami wysłana klientowi do potwierdzenia.

## Postawa programisty

- **ciekawość** i założenie, że klient zna swoją dziedzinę lepiej niż my,
- nie proponuj technologii, zanim zrozumiesz problem,
- mów otwarcie o **kosztach i kompromisach** („to możliwe, ale wydłuży projekt o dwa tygodnie”),
- **nie obiecuj** od razu — „sprawdzę i odpowiem do jutra”,
- zapisuj **pytania otwarte** (do wyjaśnienia) i wracaj do nich.

## Na egzaminie

- Lejek pytań: **otwarte → doprecyzowujące → zamknięte**.
- Pytaj o cel, użytkowników, obecny proces, dane, wyjątki, wymagania niefunkcjonalne, priorytety.
- **5× dlaczego** — od podanego rozwiązania do prawdziwej potrzeby.
- Pytania „co jeśli…” ujawniają przypadki brzegowe.
- Niejasne słowa („szybko”, „prosto”) zamieniaj na mierzalne kryteria; ustalenia potwierdzaj na piśmie.

## Sprawdź się

1. Czym różni się pytanie otwarte od zamkniętego? Podaj po jednym przykładzie.
2. Klient chce „żeby aplikacja wysyłała SMS-y”. Zadaj dwa pytania, które pomogą zrozumieć potrzebę.
3. Co jest nie tak z pytaniem „Chcecie chyba wersję mobilną, prawda?”
4. Zamień wymaganie „system ma być szybki” na mierzalne, zadając odpowiednie pytanie.
5. Na czym polega technika 5× dlaczego?

**Odpowiedzi:** 1. Otwarte zachęca do swobodnej odpowiedzi („Jak dziś obsługujecie reklamacje?”), zamknięte wymaga krótkiej odpowiedzi tak/nie lub wyboru („Czy reklamację można złożyć bez konta?”). 2. Np. „Komu i w jakich sytuacjach mają być wysyłane SMS-y?” oraz „Co ma się stać, gdy SMS nie dotrze?” (lub „Jaki problem mają rozwiązać — przypomnienia, potwierdzenia?”). 3. To pytanie sugerujące — narzuca odpowiedź; lepiej zapytać otwarcie, z jakich urządzeń korzystają użytkownicy. 4. Np. zapytać „W jakim czasie powinna wczytać się lista zamówień i przy ilu jednoczesnych użytkownikach?” → „Lista zamówień wczytuje się w czasie poniżej 2 s przy 50 użytkownikach”. 5. Na wielokrotnym dopytywaniu „dlaczego?”, aby od rozwiązania zaproponowanego przez klienta dojść do rzeczywistej przyczyny i potrzeby.
