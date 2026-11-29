**W skrócie:** testy interfejsu (GUI/UI) sprawdzają, czy elementy ekranu **wyglądają i działają** zgodnie z projektem: rozmieszczenie, teksty, kolory, reakcje na kliknięcia i wpisywanie, walidacja formularzy, komunikaty, nawigacja, działanie na różnych rozdzielczościach i urządzeniach. **Testy prototypu** odbywają się **wcześniej** — na makiecie lub klikalnym prototypie (Figma), zanim powstanie kod, żeby tanio wykryć problemy z układem i ścieżkami użytkownika. Testy UI wykonuje się **ręcznie** (lista kontrolna) i **automatycznie** (Selenium, Playwright, Cypress).

## Testowanie prototypu

**Prototyp** — od szkicu na papierze, przez wireframe, po klikalną makietę. Testy prototypu:
- weryfikują **wymagania** z klientem („czy o to chodziło?”),
- sprawdzają **przepływ** (ile kroków do celu, czy użytkownik wie, gdzie kliknąć),
- wykrywają problemy, zanim naprawa będzie kosztowna (zmiana makiety: minuty; zmiana gotowej aplikacji: dni).

| Metoda | Opis |
|---|---|
| **test papierowy** | użytkownik „klika” palcem w wydrukowane ekrany, moderator podmienia kartki |
| **klikalny prototyp** | Figma/Adobe XD — przejścia między ekranami bez kodu |
| **test pięciu sekund** | użytkownik patrzy 5 s na ekran i mówi, co zapamiętał — czy przekaz jest jasny |
| **test pierwszego kliknięcia** | gdzie użytkownik kliknie, by wykonać zadanie? |
| **sortowanie kart** | użytkownicy grupują funkcje — pomaga zaprojektować menu |
| **przegląd z klientem** | omówienie każdego ekranu z zamawiającym |

## Lista kontrolna testu interfejsu (ręczny)

### Wygląd i układ
- [ ] zgodność z makietą: kolejność elementów, rozmiary, odstępy, kolory, czcionki,
- [ ] teksty bez literówek, spójna terminologia, poprawne polskie znaki,
- [ ] wyrównanie elementów, brak nachodzenia i uciętych tekstów,
- [ ] ikony i obrazy wyświetlają się (brak „pustych” prostokątów),
- [ ] spójność stylu między ekranami (te same przyciski wyglądają tak samo).

### Działanie
- [ ] każdy przycisk i link wykonuje właściwą akcję,
- [ ] przyciski nieaktywne, gdy akcja niedozwolona (np. „Zapisz” bez wymaganych danych),
- [ ] **walidacja formularzy**: komunikaty przy błędnych danych, przy właściwym polu, zrozumiałe,
- [ ] pola mają właściwy typ klawiatury (numeryczna, e-mail) i maksymalną długość,
- [ ] potwierdzenie przed operacjami nieodwracalnymi (usunięcie),
- [ ] informacja o postępie przy dłuższych operacjach (wskaźnik ładowania),
- [ ] komunikaty sukcesu i błędu, w tym przy braku sieci.

### Nawigacja
- [ ] menu prowadzi do właściwych ekranów, przycisk „Wstecz” działa przewidywalnie,
- [ ] kolejność przechodzenia **klawiszem Tab** jest logiczna, widoczny fokus,
- [ ] Enter zatwierdza formularz, Esc zamyka okno dialogowe.

### Responsywność i urządzenia
- [ ] różne rozdzielczości: telefon (360–414 px), tablet, laptop, monitor szerokoekranowy,
- [ ] orientacja pionowa i pozioma,
- [ ] różne przeglądarki (Chrome, Firefox, Edge, Safari) / wersje systemu,
- [ ] powiększenie tekstu systemowe i w przeglądarce,
- [ ] tryb jasny i ciemny.

### Dostępność
- [ ] etykiety pól, teksty alternatywne obrazów,
- [ ] kontrast tekstu,
- [ ] obsługa czytnikiem ekranu.

## Testy dla poszczególnych typów aplikacji

| Aplikacja | Na co zwrócić uwagę |
|---|---|
| **desktopowa** (WinForms/WPF) | zmiana rozmiaru okna (Anchor/Dock), skalowanie DPI, skróty klawiszowe, `AcceptButton`, okna modalne |
| **mobilna** (MAUI) | różne rozmiary ekranów, orientacja, klawiatura zasłaniająca pola, przycisk wstecz Androida, gesty, obszary dotyku min. ~48 dp, tryb offline |
| **webowa** (React) | RWD, różne przeglądarki, odświeżenie strony (stan), linki bezpośrednie do podstron, przycisk „Wstecz” przeglądarki |

## Automatyzacja testów interfejsu

### Narzędzia

| Narzędzie | Platforma | Cechy |
|---|---|---|
| **Selenium WebDriver** | web | klasyczne, wiele języków (C#, Java, Python, JS) |
| **Playwright** | web | nowoczesne, szybkie, Chrome/Firefox/WebKit, automatyczne czekanie, nagrywanie testów |
| **Cypress** | web | testy w przeglądarce, wygodny podgląd |
| **React Testing Library** | komponenty React | testy z perspektywy użytkownika (w Jest) |
| **Appium** | mobile | Android i iOS |
| **WinAppDriver / FlaUI** | desktop Windows | |

```javascript
// Playwright — test logowania
import { test, expect } from "@playwright/test";

test("pokazuje błąd przy złym haśle", async ({ page }) => {
  await page.goto("http://localhost:3000/logowanie");
  await page.getByLabel("E-mail").fill("ola@test.pl");
  await page.getByLabel("Hasło").fill("zle");
  await page.getByRole("button", { name: "Zaloguj" }).click();
  await expect(page.getByText("Nieprawidłowy e-mail lub hasło")).toBeVisible();
  await expect(page).toHaveURL(/logowanie/);
});
```

Dobre praktyki automatyzacji UI:
- wybieraj elementy **tak, jak użytkownik** (rola, etykieta, tekst) lub stabilnymi atrybutami testowymi (`data-testid`), a nie kruchymi ścieżkami CSS/XPath,
- nie używaj sztywnych opóźnień (`sleep(3000)`) — czekaj na warunek,
- testy E2E są **wolne i kruche** — automatyzuj najważniejsze ścieżki, resztę sprawdzaj testami jednostkowymi (piramida testów).

### Testy regresji wizualnej

Narzędzie robi zrzut ekranu i porównuje z wzorcem piksel po pikselu (Playwright `toHaveScreenshot()`, Percy, Chromatic). Wykrywa niezamierzone zmiany wyglądu.

## Piramida testów

```text
        /\        E2E / UI — mało, wolne, drogie
       /  \
      /----\      integracyjne — średnio
     /      \
    /--------\    jednostkowe — dużo, szybkie, tanie
```

Większość logiki sprawdza się testami jednostkowymi; testy interfejsu pokrywają kluczowe ścieżki użytkownika (logowanie, zakup, rezerwacja).

## Na egzaminie

- Testy UI: wygląd zgodny z projektem, działanie kontrolek, walidacja, komunikaty, nawigacja, responsywność.
- Testy prototypu — na makiecie/klikalnym prototypie, **przed** implementacją, tanio wykrywają problemy.
- Sprawdź różne rozdzielczości, orientacje, przeglądarki, klawiaturę (Tab).
- Automatyzacja: Selenium, Playwright, Cypress (web), Appium (mobile).
- Piramida testów: dużo jednostkowych, mniej integracyjnych, najmniej UI.

## Sprawdź się

1. Dlaczego warto testować prototyp przed napisaniem kodu?
2. Wymień pięć elementów, które sprawdzisz w ręcznym teście formularza rejestracji.
3. Jakie problemy specyficzne dla aplikacji mobilnej sprawdzisz w teście interfejsu?
4. Dlaczego w automatycznych testach UI unika się sztywnych opóźnień typu `sleep(3000)`?
5. Co oznacza piramida testów?

**Odpowiedzi:** 1. Zmiana makiety jest szybka i tania, a pozwala wcześnie wykryć niezrozumiałe ścieżki, brakujące funkcje i nieporozumienia z klientem. 2. Np. komunikaty walidacji przy błędnych danych, przycisk nieaktywny bez wymaganych pól, kolejność Tab, poprawne etykiety i teksty, wygląd na telefonie, komunikat po udanej rejestracji. 3. Np. różne rozmiary ekranu i orientacja, klawiatura zasłaniająca pola, przycisk „wstecz” Androida, rozmiar obszarów dotyku, brak sieci. 4. Spowalniają testy i są zawodne (czasem za krótkie, czasem zbędnie długie) — lepiej czekać na konkretny warunek. 5. Zasadę, że testów jednostkowych powinno być najwięcej, integracyjnych mniej, a testów interfejsu/E2E najmniej, bo są wolne i kosztowne.
