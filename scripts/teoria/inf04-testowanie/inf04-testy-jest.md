**W skrócie:** **test jednostkowy** sprawdza automatycznie najmniejszy fragment kodu — zwykle jedną funkcję — dla wybranych danych wejściowych: czy wynik jest równy oczekiwanemu. **Jest** to najpopularniejszy framework testów JavaScriptu (wbudowany w Create React App). Testy grupuje się w **`describe`**, pojedynczy przypadek opisuje **`it`** (lub `test`), a oczekiwanie wyraża **`expect(wynik).toBe(oczekiwane)`** z odpowiednim **matcherem**. Testy uruchamia **`npm test`** (lub `npx jest`), a pliki nazywa się `*.test.js`.

## Instalacja i uruchomienie

```bash
npm install --save-dev jest          # w projektach bez CRA
npx jest                             # uruchomienie wszystkich testów
npx jest --watch                     # tryb obserwacji — ponowne uruchamianie po zmianach
npx jest --coverage                  # raport pokrycia kodu testami
npm test                             # w CRA (Jest skonfigurowany); w Vite — zwykle Vitest (ta sama składnia)
```

```json
// package.json
{ "scripts": { "test": "jest" } }
```

Jest wyszukuje pliki `*.test.js`, `*.spec.js` i pliki w katalogu `__tests__`.

## Pierwszy test

```javascript
// matematyka.js
function dodaj(a, b) {
  return a + b;
}
function silnia(n) {
  if (n < 0) throw new Error("Silnia liczby ujemnej");
  return n <= 1 ? 1 : n * silnia(n - 1);
}
module.exports = { dodaj, silnia };      // lub: export { dodaj, silnia };
```

```javascript
// matematyka.test.js
const { dodaj, silnia } = require("./matematyka");

describe("dodaj", () => {
  it("dodaje dwie liczby dodatnie", () => {
    expect(dodaj(2, 3)).toBe(5);
  });

  it("radzi sobie z liczbami ujemnymi", () => {
    expect(dodaj(-4, 1)).toBe(-3);
  });
});

describe("silnia", () => {
  test("0! = 1", () => {
    expect(silnia(0)).toBe(1);
  });

  test("5! = 120", () => {
    expect(silnia(5)).toBe(120);
  });

  test("rzuca błąd dla liczby ujemnej", () => {
    expect(() => silnia(-1)).toThrow("Silnia liczby ujemnej");
  });
});
```

Wynik w konsoli:

```text
PASS  ./matematyka.test.js
  dodaj
    ✓ dodaje dwie liczby dodatnie (2 ms)
    ✓ radzi sobie z liczbami ujemnymi
  silnia
    ✓ 0! = 1
    ✓ 5! = 120
    ✓ rzuca błąd dla liczby ujemnej (1 ms)

Tests: 5 passed, 5 total
```

| Element | Rola |
|---|---|
| `describe(nazwa, fn)` | **grupa** testów (np. dla jednej funkcji lub modułu), można zagnieżdżać |
| `it(nazwa, fn)` / `test(nazwa, fn)` | **jeden przypadek testowy** (to synonimy) |
| `expect(wartosc)` | rozpoczyna asercję |
| matcher (`toBe`, `toEqual`…) | określa oczekiwanie |

Nazwy testów piszemy tak, by czytane razem tworzyły zdanie opisujące zachowanie: „dodaj — dodaje dwie liczby dodatnie”.

## Najważniejsze matchery

| Matcher | Sprawdza | Przykład |
|---|---|---|
| `toBe(x)` | równość ścisła (`Object.is`) — liczby, napisy, logiczne | `expect(2 + 2).toBe(4)` |
| `toEqual(obj)` | **głęboka** równość obiektów i tablic | `expect([1, 2]).toEqual([1, 2])` |
| `toStrictEqual` | jak `toEqual`, ale ściślej (pola `undefined`, typy) | |
| `toBeCloseTo(x, cyfry)` | liczby zmiennoprzecinkowe | `expect(0.1 + 0.2).toBeCloseTo(0.3)` |
| `toBeTruthy()` / `toBeFalsy()` | prawdziwość | |
| `toBeNull()`, `toBeUndefined()`, `toBeDefined()` | | |
| `toBeGreaterThan(x)`, `toBeLessThanOrEqual(x)` | porównania | |
| `toContain(el)` | element w tablicy / fragment w napisie | `expect(["a", "b"]).toContain("a")` |
| `toHaveLength(n)` | długość | `expect("abc").toHaveLength(3)` |
| `toMatch(/regex/)` | napis pasuje do wyrażenia | `expect(email).toMatch(/@/)` |
| `toHaveProperty("klucz", wartosc)` | właściwość obiektu | |
| `toThrow(komunikat?)` | funkcja rzuca wyjątek — **przekaż funkcję**, nie wynik | `expect(() => f()).toThrow()` |
| `.not` | zaprzeczenie | `expect(x).not.toBe(0)` |

Pułapka: `expect([1, 2]).toBe([1, 2])` **nie przejdzie** — to dwa różne obiekty; dla tablic i obiektów `toEqual`.

## Wzorzec AAA

```javascript
it("dodaje produkt do pustego koszyka", () => {
  // Arrange — przygotowanie
  const koszyk = new Koszyk();
  // Act — działanie
  koszyk.dodaj({ id: 1, cena: 10 }, 2);
  // Assert — sprawdzenie
  expect(koszyk.suma()).toBe(20);
  expect(koszyk.liczbaPozycji()).toBe(1);
});
```

Dobry test: **szybki**, **niezależny** od innych, **powtarzalny**, sprawdza **jedną rzecz**, ma czytelną nazwę (zasady **FIRST**: Fast, Independent, Repeatable, Self-validating, Timely).

## Przygotowanie i sprzątanie

```javascript
let koszyk;
beforeEach(() => { koszyk = new Koszyk(); });   // przed KAŻDYM testem — świeży obiekt
afterEach(() => { /* sprzątanie */ });
beforeAll(() => { /* raz przed wszystkimi, np. połączenie */ });
afterAll(() => { /* raz po wszystkich */ });
```

## Testy parametryzowane

```javascript
test.each([
  [0, 1],
  [1, 1],
  [5, 120],
  [10, 3628800],
])("silnia(%i) = %i", (n, oczekiwane) => {
  expect(silnia(n)).toBe(oczekiwane);
});
```

## Kod asynchroniczny

```javascript
test("pobiera użytkownika", async () => {
  const u = await pobierzUzytkownika(1);
  expect(u).toHaveProperty("name");
});

test("odrzuca dla złego id", async () => {
  await expect(pobierzUzytkownika(-1)).rejects.toThrow();
});
```

## Atrapy (mock)

Testy jednostkowe nie powinny łączyć się z prawdziwym serwerem — zależności zastępuje się **atrapami**:

```javascript
const zapisz = jest.fn();                       // funkcja-atrapa
przetworz([1, 2], zapisz);
expect(zapisz).toHaveBeenCalledTimes(2);
expect(zapisz).toHaveBeenCalledWith(1);

global.fetch = jest.fn(() =>
  Promise.resolve({ ok: true, json: () => Promise.resolve({ id: 1, name: "Ola" }) })
);
```

## Testowanie komponentów React

Z biblioteką **React Testing Library** (w CRA dołączona):

```javascript
import { render, screen, fireEvent } from "@testing-library/react";
import Licznik from "./Licznik";

test("zwiększa licznik po kliknięciu", () => {
  render(<Licznik />);
  fireEvent.click(screen.getByText("+1"));
  expect(screen.getByText("Kliknięto 1 razy")).toBeInTheDocument();
});
```

Testuje się to, co **widzi i robi użytkownik** (tekst, przyciski), a nie szczegóły implementacji.

## Pokrycie kodu (coverage)

`npx jest --coverage` pokazuje, jaki procent **instrukcji, gałęzi, funkcji i linii** wykonał się w testach. Wysokie pokrycie nie gwarantuje braku błędów, ale niskie pokazuje nieprzetestowane miejsca.

## TDD — Test-Driven Development

1. **Czerwony** — napisz test dla nowej funkcji (nie przechodzi).
2. **Zielony** — napisz najprostszy kod, żeby test przeszedł.
3. **Refaktoryzacja** — popraw kod, testy nadal przechodzą.

## Na egzaminie

- `describe` — grupa, `it`/`test` — przypadek, `expect(...).toBe(...)` — asercja.
- `toBe` dla wartości prostych, `toEqual` dla obiektów i tablic, `toBeCloseTo` dla ułamków.
- Wyjątek: `expect(() => f()).toThrow()`.
- Pliki `nazwa.test.js`, uruchomienie `npm test` / `npx jest`.
- Testy obejmują przypadki typowe, **brzegowe** (0, pusta tablica) i błędne dane.

## Sprawdź się

1. Czym różni się `describe` od `it`?
2. Dlaczego `expect({a: 1}).toBe({a: 1})` nie przechodzi i jakiego matchera użyć?
3. Napisz test sprawdzający, że `czyParzysta(4)` zwraca `true`.
4. Jak sprawdzić, że funkcja `dziel(1, 0)` rzuca wyjątek?
5. Po co w testach `beforeEach`?

**Odpowiedzi:** 1. `describe` grupuje powiązane testy, `it` definiuje jeden przypadek testowy. 2. `toBe` porównuje referencje, a to dwa różne obiekty — trzeba użyć `toEqual`. 3. `it("4 jest parzysta", () => { expect(czyParzysta(4)).toBe(true); });`. 4. `expect(() => dziel(1, 0)).toThrow();` — przekazujemy funkcję, a nie wynik wywołania. 5. Do przygotowania świeżego stanu przed każdym testem, żeby testy były od siebie niezależne.
