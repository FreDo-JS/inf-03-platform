**W skrócie:** JavaScript działa w **jednym wątku**, więc operacje trwające dłużej (pobieranie danych z serwera, odczyt pliku, timer) są **asynchroniczne** — nie blokują strony, a wynik dostarczają później. Wynik operacji asynchronicznej reprezentuje **Promise** (obietnica) w jednym z trzech stanów: *pending*, *fulfilled*, *rejected*. Obsługuje się go metodami **`.then()` / `.catch()`** albo czytelniej słowami **`async` / `await`** z `try-catch`. Dane z serwera pobiera funkcja **`fetch`**, a przesyła się je w formacie **JSON** (`JSON.parse`, `JSON.stringify`, `response.json()`).

## Pętla zdarzeń — skąd asynchroniczność

```javascript
console.log("1");
setTimeout(() => console.log("2"), 0);
Promise.resolve().then(() => console.log("3"));
console.log("4");
// wynik: 1, 4, 3, 2
```

Kod synchroniczny wykonuje się do końca; potem silnik obsługuje **mikrozadania** (obietnice), a następnie **makrozadania** (timery, zdarzenia). Dlatego `setTimeout(…, 0)` wykona się po obietnicy.

![Animacja: zwykły kod wypisuje 1 i 4, potem mikrozadanie z obietnicy wypisuje 3, a na końcu makrozadanie z timera wypisuje 2](#wizualizacja-petla-zdarzen)

## Callback — styl dawny

```javascript
setTimeout(() => console.log("po sekundzie"), 1000);
przycisk.addEventListener("click", () => { /* ... */ });
```

Zagnieżdżanie wielu callbacków („callback hell”) jest nieczytelne — stąd obietnice.

## Promise

```javascript
const losuj = () =>
  new Promise((resolve, reject) => {
    setTimeout(() => {
      const x = Math.random();
      if (x > 0.2) resolve(x);              // sukces
      else reject(new Error("Pech!"));      // błąd
    }, 500);
  });

losuj()
  .then((wynik) => {
    console.log("Wylosowano", wynik);
    return wynik * 10;                       // przekazanie dalej
  })
  .then((razy10) => console.log(razy10))
  .catch((blad) => console.error(blad.message))
  .finally(() => console.log("koniec"));
```

| Stan | Znaczenie |
|---|---|
| **pending** | w toku |
| **fulfilled** | zakończona sukcesem — wywołuje `then` |
| **rejected** | zakończona błędem — wywołuje `catch` |

Wiele obietnic naraz:

| Metoda | Wynik |
|---|---|
| `Promise.all([p1, p2])` | czeka na **wszystkie**; błąd jednej = błąd całości |
| `Promise.allSettled([...])` | czeka na wszystkie, zwraca status każdej |
| `Promise.race([...])` | pierwsza zakończona (sukces lub błąd) |
| `Promise.any([...])` | pierwsza zakończona **sukcesem** |

## async / await

`async` przed funkcją sprawia, że **zawsze zwraca Promise**. `await` (tylko w funkcji `async` lub na najwyższym poziomie modułu) **czeka** na wynik obietnicy, nie blokując strony.

```javascript
async function pobierzUzytkownika(id) {
  try {
    const odp = await fetch(`https://jsonplaceholder.typicode.com/users/${id}`);
    if (!odp.ok) throw new Error(`Błąd HTTP ${odp.status}`);
    const dane = await odp.json();
    return dane;
  } catch (e) {
    console.error("Nie udało się pobrać:", e.message);
    return null;
  }
}

const u = await pobierzUzytkownika(1);
```

Równolegle zamiast po kolei:

```javascript
// po kolei — czas = suma
const a = await fetch("/api/a");
const b = await fetch("/api/b");

// równolegle — czas = najdłuższe żądanie
const [ra, rb] = await Promise.all([fetch("/api/a"), fetch("/api/b")]);
```

## fetch

```javascript
// GET
const odp = await fetch("/api/produkty");
const produkty = await odp.json();

// POST z danymi JSON
const nowy = await fetch("/api/produkty", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ nazwa: "Mysz", cena: 49.99 }),
});
if (!nowy.ok) throw new Error("Nie zapisano");

// PUT / DELETE
await fetch(`/api/produkty/${id}`, { method: "DELETE" });

// z tokenem
await fetch("/api/zamowienia", { headers: { Authorization: `Bearer ${token}` } });
```

**Ważne:** `fetch` odrzuca obietnicę **tylko przy błędzie sieci**. Odpowiedzi **404 i 500 to „sukces”** obietnicy — trzeba sprawdzić `odp.ok` (true dla 200–299) lub `odp.status`.

Obiekt `Response`: `ok`, `status`, `statusText`, `headers`, metody `json()`, `text()`, `blob()` — każda zwraca Promise.

**axios** — popularna biblioteka zamiast `fetch`: sama zamienia JSON i rzuca błąd przy statusach 4xx/5xx (`const { data } = await axios.get("/api/produkty")`).

## JSON

**JavaScript Object Notation** — tekstowy format wymiany danych.

```json
{
  "id": 1,
  "imie": "Ola",
  "aktywna": true,
  "oceny": [5, 4, 6],
  "adres": { "miasto": "Kraków", "kod": "30-001" },
  "telefon": null
}
```

Reguły: klucze **w podwójnych cudzysłowach**, napisy też w podwójnych, brak przecinka po ostatnim elemencie, brak komentarzy, brak funkcji i `undefined`. Typy: obiekt, tablica, napis, liczba, `true`/`false`, `null`. Daty przesyła się jako napisy (ISO 8601: `"2026-11-29T10:00:00Z"`).

```javascript
const obiekt = JSON.parse('{"imie":"Ola","wiek":17}');   // tekst → obiekt
const tekst = JSON.stringify(obiekt);                     // obiekt → tekst
const ladny = JSON.stringify(obiekt, null, 2);            // z wcięciami

localStorage.setItem("koszyk", JSON.stringify(koszyk));   // localStorage przechowuje tylko tekst
const koszyk2 = JSON.parse(localStorage.getItem("koszyk") ?? "[]");
```

`JSON.parse` niepoprawnego tekstu rzuca `SyntaxError` — przy danych z zewnątrz otaczaj go `try-catch`.

## Pobieranie danych w React

```javascript
import { useEffect, useState } from "react";

function ListaUzytkownikow() {
  const [dane, setDane] = useState([]);
  const [ladowanie, setLadowanie] = useState(true);
  const [blad, setBlad] = useState(null);

  useEffect(() => {
    const kontroler = new AbortController();          // anulowanie przy opuszczeniu komponentu

    async function pobierz() {
      try {
        const odp = await fetch("https://jsonplaceholder.typicode.com/users",
                                { signal: kontroler.signal });
        if (!odp.ok) throw new Error(`HTTP ${odp.status}`);
        setDane(await odp.json());
      } catch (e) {
        if (e.name !== "AbortError") setBlad(e.message);
      } finally {
        setLadowanie(false);
      }
    }
    pobierz();
    return () => kontroler.abort();
  }, []);                                             // raz po zamontowaniu

  if (ladowanie) return <p>Ładowanie...</p>;
  if (blad) return <p className="blad">Błąd: {blad}</p>;
  return (
    <ul>
      {dane.map((u) => <li key={u.id}>{u.name} — {u.email}</li>)}
    </ul>
  );
}
```

Funkcji przekazanej do `useEffect` **nie** oznacza się `async` (musi zwracać funkcję sprzątającą, a nie Promise) — dlatego wewnątrz definiuje się osobną funkcję asynchroniczną.

Trzy stany każdego pobierania: **ładowanie**, **błąd**, **dane** — interfejs powinien pokazać każdy z nich.

## Asynchroniczność w C# — dla porównania

```csharp
async Task<List<Produkt>> PobierzAsync()
{
    using var http = new HttpClient();
    return await http.GetFromJsonAsync<List<Produkt>>("https://api.example.com/produkty") ?? new();
}
```

`Task` w C# odpowiada `Promise` w JS, `async/await` działa analogicznie.

## Na egzaminie

- Promise: pending → fulfilled (`then`) / rejected (`catch`).
- `async` funkcja zwraca Promise; `await` czeka na wynik; błędy — `try-catch`.
- `fetch(url)` → `await odp.json()`; sprawdź `odp.ok` — 404 nie rzuca wyjątku.
- POST: `method`, `headers: {"Content-Type": "application/json"}`, `body: JSON.stringify(obj)`.
- `JSON.parse` (tekst → obiekt), `JSON.stringify` (obiekt → tekst).

## Sprawdź się

1. W jakiej kolejności zostaną wypisane liczby: `console.log(1); setTimeout(() => console.log(2)); console.log(3);`?
2. Serwer zwrócił 404. Czy `fetch` wywoła blok `catch`? Jak wykryć błąd?
3. Zapisz wywołanie `fetch` wysyłające obiekt `{ login: "ola" }` metodą POST jako JSON.
4. Który z zapisów jest poprawnym JSON-em: `{imie: 'Ola'}` czy `{"imie": "Ola"}`?
5. Dlaczego w `useEffect` nie pisze się `useEffect(async () => { ... })`?

**Odpowiedzi:** 1. 1, 3, 2. 2. Nie — obietnica się spełni; trzeba sprawdzić `odp.ok` lub `odp.status` i samemu rzucić błąd. 3. `fetch("/api/login", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ login: "ola" }) })`. 4. `{"imie": "Ola"}` — klucze i napisy muszą być w podwójnych cudzysłowach. 5. Funkcja `async` zwraca Promise, a `useEffect` oczekuje, że funkcja zwróci nic albo funkcję sprzątającą.
