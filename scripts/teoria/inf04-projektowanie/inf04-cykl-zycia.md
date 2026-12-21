**W skrócie:** **cykl życia oprogramowania** (SDLC) to etapy od pomysłu do wycofania programu: analiza wymagań → projektowanie → implementacja → testowanie → wdrożenie → utrzymanie. **Model cyklu życia** określa, w jakiej kolejności i ile razy te etapy się przechodzi. **Kaskadowy** robi każdy etap raz, po kolei; **spiralny** powtarza je w pętlach z analizą ryzyka; **z prototypem** zaczyna od szybkiej makiety pokazanej klientowi; **zwinne** (Agile, Scrum) dostarczają działający program w krótkich iteracjach.

## Etapy cyklu życia

| Etap | Co się dzieje | Produkt |
|---|---|---|
| 1. **Analiza wymagań** | rozmowy z klientem, określenie, co program ma robić | specyfikacja wymagań |
| 2. **Projektowanie** | architektura, baza danych, interfejs, wybór technologii | dokumentacja projektowa, diagramy UML, makiety |
| 3. **Implementacja** | pisanie kodu | kod źródłowy |
| 4. **Testowanie** | wyszukiwanie błędów, sprawdzenie zgodności z wymaganiami | raporty z testów |
| 5. **Wdrożenie** | instalacja u klienta, migracja danych, szkolenia | działający system, instrukcja |
| 6. **Utrzymanie (konserwacja)** | poprawki błędów, aktualizacje, nowe funkcje | kolejne wersje |
| 7. **Wycofanie** | zastąpienie nowym systemem, archiwizacja danych | — |

Utrzymanie to zwykle **najdłuższy i najdroższy** etap — program działa latami.

## Model kaskadowy (wodospadowy, waterfall)

Etapy wykonywane **sekwencyjnie**, każdy kończy się dokumentem, następny zaczyna się dopiero po zamknięciu poprzedniego. Powrót do wcześniejszego etapu jest kosztowny.

```text
Wymagania → Projekt → Implementacja → Testy → Wdrożenie → Utrzymanie
```

| Zalety | Wady |
|---|---|
| prosty, łatwy do planowania i rozliczenia | klient widzi produkt dopiero na końcu |
| dokładna dokumentacja | trudno wprowadzać zmiany wymagań |
| dobry przy stabilnych, dobrze znanych wymaganiach | błędy z analizy wychodzą późno i drogo kosztują |

Odmiana: **model V** — każdemu etapowi tworzenia odpowiada etap testowania (wymagania ↔ testy akceptacyjne, projekt ↔ testy integracyjne, moduły ↔ testy jednostkowe).

Kiedy: systemy o niezmiennych wymaganiach, projekty regulowane prawnie, oprogramowanie urządzeń medycznych, zamówienia publiczne.

## Model spiralny

Zaproponowany przez Barry'ego Boehma. Projekt przechodzi **kolejne pętle spirali**, a każda obejmuje cztery ćwiartki:
1. **określenie celów** i alternatyw,
2. **analiza ryzyka** (często z prototypem),
3. **realizacja i testy** danej wersji,
4. **ocena przez klienta i planowanie** kolejnej pętli.

| Zalety | Wady |
|---|---|
| nacisk na **zarządzanie ryzykiem** | złożony i kosztowny |
| wczesne wykrywanie problemów | wymaga doświadczenia w ocenie ryzyka |
| elastyczny wobec zmian | nieopłacalny w małych projektach |

Kiedy: duże, drogie, ryzykowne projekty (systemy bankowe, wojskowe, nowe technologie).

![Animacja: projekt idzie po spirali od środka i w każdej pętli przechodzi przez cele, analizę ryzyka, realizację i ocenę klienta](#wizualizacja-model-spiralny)

## Model z prototypem (prototypowanie)

Najpierw powstaje **szybki prototyp** — makieta interfejsu lub uproszczona wersja programu. Klient go ogląda i zgłasza uwagi, dzięki czemu precyzują się wymagania. Potem:
- prototyp **wyrzuca się** i buduje właściwy system (prototyp jednorazowy, *throwaway*), albo
- prototyp **rozwija się** stopniowo w gotowy produkt (prototyp ewolucyjny).

| Zalety | Wady |
|---|---|
| klient szybko widzi efekt, łatwiej ustalić wymagania | klient może uznać prototyp za prawie gotowy produkt |
| mniejsze ryzyko nieporozumień | pokusa rozwijania prowizorycznego kodu |
| dobry do projektowania interfejsu | koszt prototypu |

Kiedy: klient nie potrafi dokładnie określić wymagań, nowy typ aplikacji, ważny interfejs użytkownika.

## Modele przyrostowy i iteracyjny

- **Przyrostowy** — system dostarczany w częściach (przyrostach), każda dodaje funkcje: najpierw logowanie i lista produktów, potem koszyk, potem płatności.
- **Iteracyjny** — cały system budowany w powtarzanych cyklach, każdy poprawia i rozszerza poprzednią wersję.

## Metodyki zwinne (Agile)

**Manifest Agile** (2001) stawia:
- **ludzi i interakcje** ponad procesy i narzędzia,
- **działające oprogramowanie** ponad obszerną dokumentację,
- **współpracę z klientem** ponad negocjacje umów,
- **reagowanie na zmiany** ponad realizację planu.

Praca w krótkich iteracjach (1–4 tygodnie), po każdej działająca wersja programu, ciągły kontakt z klientem, zmiany wymagań są mile widziane.

| Metodyka | Cechy |
|---|---|
| **Scrum** | sprinty, role (Product Owner, Scrum Master, zespół), backlog, daily |
| **Kanban** | tablica z kolumnami (Do zrobienia / W toku / Gotowe), limity pracy w toku, ciągły przepływ |
| **XP (Extreme Programming)** | programowanie w parach, TDD, ciągła integracja, częste wydania |

## Porównanie

| Cecha | Kaskadowy | Spiralny | Z prototypem | Zwinny |
|---|---|---|---|---|
| Zmiany wymagań | trudne | możliwe w kolejnej pętli | na etapie prototypu | stale mile widziane |
| Kontakt z klientem | na początku i końcu | po każdej pętli | przy ocenie prototypu | ciągły |
| Działająca wersja | na końcu | po każdej pętli | prototyp szybko | po każdej iteracji |
| Dokumentacja | bardzo obszerna | obszerna | średnia | minimalna, „wystarczająca” |
| Najlepszy dla | stabilnych wymagań | dużych i ryzykownych projektów | niejasnych wymagań | zmiennych wymagań, startupów |

## Na egzaminie

- Kaskadowy: etapy po kolei, raz; trudno wprowadzać zmiany.
- Spiralny: pętle z **analizą ryzyka**.
- Prototypowy: makieta dla klienta, by doprecyzować wymagania.
- Zwinny: krótkie iteracje, działający program po każdej, ciągły kontakt z klientem.
- Najdroższy etap w całym cyklu to zwykle utrzymanie.

## Sprawdź się

1. Który model wybierzesz, gdy klient nie wie dokładnie, jak ma wyglądać aplikacja?
2. Czym wyróżnia się model spiralny na tle pozostałych?
3. Wymień etapy modelu kaskadowego w kolejności.
4. Jaka jest główna wada modelu kaskadowego?
5. Podaj dwie zasady z Manifestu Agile.

**Odpowiedzi:** 1. Model z prototypem (ewentualnie zwinny). 2. Analizą ryzyka w każdej pętli spirali. 3. Analiza wymagań, projektowanie, implementacja, testowanie, wdrożenie, utrzymanie. 4. Trudność i wysoki koszt wprowadzania zmian, a klient widzi produkt dopiero na końcu. 5. Np. działające oprogramowanie ponad obszerną dokumentację; reagowanie na zmiany ponad realizację planu.
