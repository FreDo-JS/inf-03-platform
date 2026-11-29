**W skrócie:** zdarzenia w React podpina się atrybutami w **camelCase** z przekazaną **funkcją** (nie jej wywołaniem): `onClick={obsluz}`, `onChange={(e) => setImie(e.target.value)}`. Pola formularza są zwykle **kontrolowane** — ich wartość pochodzi ze stanu (`value={imie}`), a każda zmiana aktualizuje stan. Wysłanie formularza obsługuje się w `onSubmit` z **`e.preventDefault()`** (bez przeładowania strony). **Walidację** robi się w komponencie: sprawdza wartości stanu, zapisuje komunikaty błędów w stanie i wyświetla je przy polach.

## Podpinanie zdarzeń

```javascript
function Przyciski() {
  const powitaj = () => alert("Cześć!");
  const pokaz = (imie) => alert("Cześć, " + imie);

  return (
    <>
      <button onClick={powitaj}>OK</button>                  {/* przekazanie funkcji */}
      <button onClick={() => pokaz("Ola")}>Z parametrem</button> {/* funkcja strzałkowa */}
      {/* BŁĄD: onClick={powitaj()} — wywołałoby funkcję od razu przy renderze */}
    </>
  );
}
```

| Zdarzenie | Kiedy |
|---|---|
| `onClick`, `onDoubleClick` | kliknięcie |
| `onChange` | zmiana wartości pola (w React — **przy każdym znaku**, nie dopiero po opuszczeniu pola) |
| `onInput` | wpisanie znaku |
| `onSubmit` | wysłanie formularza |
| `onFocus`, `onBlur` | uzyskanie / utrata fokusu |
| `onKeyDown`, `onKeyUp` | klawiatura (`e.key === "Enter"`) |
| `onMouseEnter`, `onMouseLeave`, `onMouseMove` | mysz |
| `onScroll` | przewijanie |

Obiekt zdarzenia (`e`) to **SyntheticEvent** — jednolity dla wszystkich przeglądarek: `e.target` (element), `e.target.value`, `e.target.checked`, `e.key`, `e.preventDefault()`, `e.stopPropagation()`.

## Pola kontrolowane

```javascript
import { useState } from "react";

function Formularz() {
  const [imie, setImie] = useState("");
  const [zgoda, setZgoda] = useState(false);
  const [klasa, setKlasa] = useState("3a");
  const [plec, setPlec] = useState("");

  return (
    <form>
      <input value={imie} onChange={(e) => setImie(e.target.value)} />

      <input type="checkbox" checked={zgoda} onChange={(e) => setZgoda(e.target.checked)} />

      <select value={klasa} onChange={(e) => setKlasa(e.target.value)}>
        <option value="3a">3a</option>
        <option value="4a">4a</option>
      </select>

      <label>
        <input type="radio" name="plec" value="K" checked={plec === "K"}
               onChange={(e) => setPlec(e.target.value)} /> K
      </label>
      <label>
        <input type="radio" name="plec" value="M" checked={plec === "M"}
               onChange={(e) => setPlec(e.target.value)} /> M
      </label>

      <textarea value={imie} onChange={(e) => setImie(e.target.value)} />
    </form>
  );
}
```

- tekst, select, textarea — `value` + `e.target.value`,
- checkbox — **`checked`** + `e.target.checked`,
- radio — `checked={stan === wartosc}`,
- liczba z pola: `Number(e.target.value)` lub `parseFloat` (`value` zawsze jest napisem!).

Pole z `value`, ale bez `onChange`, jest **tylko do odczytu** (React wypisze ostrzeżenie).

### Jeden stan dla całego formularza

```javascript
const [dane, setDane] = useState({ imie: "", email: "", wiek: "" });

const zmien = (e) => {
  const { name, value } = e.target;
  setDane((d) => ({ ...d, [name]: value }));      // klucz z atrybutu name
};

<input name="imie" value={dane.imie} onChange={zmien} />
<input name="email" type="email" value={dane.email} onChange={zmien} />
```

## Wysłanie formularza i walidacja

```javascript
function Rejestracja() {
  const [dane, setDane] = useState({ login: "", email: "", haslo: "", haslo2: "", wiek: "" });
  const [bledy, setBledy] = useState({});
  const [wyslano, setWyslano] = useState(false);

  const zmien = (e) => setDane({ ...dane, [e.target.name]: e.target.value });

  const waliduj = (d) => {
    const b = {};
    if (d.login.trim().length < 3) b.login = "Login musi mieć co najmniej 3 znaki";
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(d.email)) b.email = "Niepoprawny adres e-mail";
    if (d.haslo.length < 8) b.haslo = "Hasło musi mieć min. 8 znaków";
    else if (!/\d/.test(d.haslo)) b.haslo = "Hasło musi zawierać cyfrę";
    if (d.haslo2 !== d.haslo) b.haslo2 = "Hasła nie są identyczne";
    const w = Number(d.wiek);
    if (!Number.isInteger(w) || w < 13 || w > 120) b.wiek = "Wiek 13–120";
    return b;
  };

  const wyslij = (e) => {
    e.preventDefault();                       // bez przeładowania strony!
    const b = waliduj(dane);
    setBledy(b);
    if (Object.keys(b).length === 0) {
      setWyslano(true);
      console.log("Wysyłam", dane);          // np. fetch do API
    }
  };

  if (wyslano) return <p>Dziękujemy za rejestrację, {dane.login}!</p>;

  return (
    <form onSubmit={wyslij} noValidate>
      <label htmlFor="login">Login</label>
      <input id="login" name="login" value={dane.login} onChange={zmien}
             onBlur={() => setBledy(waliduj(dane))} />
      {bledy.login && <p className="blad">{bledy.login}</p>}

      <label htmlFor="email">E-mail</label>
      <input id="email" name="email" type="email" value={dane.email} onChange={zmien} />
      {bledy.email && <p className="blad">{bledy.email}</p>}

      <input name="haslo" type="password" value={dane.haslo} onChange={zmien} placeholder="Hasło" />
      {bledy.haslo && <p className="blad">{bledy.haslo}</p>}

      <input name="haslo2" type="password" value={dane.haslo2} onChange={zmien} placeholder="Powtórz hasło" />
      {bledy.haslo2 && <p className="blad">{bledy.haslo2}</p>}

      <input name="wiek" type="number" value={dane.wiek} onChange={zmien} placeholder="Wiek" />
      {bledy.wiek && <p className="blad">{bledy.wiek}</p>}

      <button type="submit" disabled={!dane.login || !dane.email}>Zarejestruj</button>
    </form>
  );
}
```

Kiedy walidować:
- **przy wysłaniu** (`onSubmit`) — zawsze,
- **przy opuszczeniu pola** (`onBlur`) — wygodne dla użytkownika,
- **na bieżąco** (`onChange`) — np. siła hasła, licznik znaków; nie pokazuj błędu, zanim użytkownik skończy pisać.

`noValidate` wyłącza dymki walidacji przeglądarki, gdy obsługujemy ją sami. Atrybuty HTML (`required`, `minLength`, `pattern`, `type="email"`) też działają, ale własna walidacja daje pełną kontrolę nad komunikatami.

**Walidacja w przeglądarce to wygoda, nie bezpieczeństwo** — serwer musi sprawdzić dane ponownie.

## Zdarzenia klawiatury i fokusu

```javascript
<input
  value={tekst}
  onChange={(e) => setTekst(e.target.value)}
  onKeyDown={(e) => { if (e.key === "Enter") dodaj(); }}
  onFocus={() => setAktywne(true)}
  onBlur={() => setAktywne(false)}
/>
<p>{tekst.length}/200 znaków</p>
```

## Pola niekontrolowane (dla porządku)

Wartość odczytuje się z DOM przez `useRef` dopiero przy wysłaniu: `const pole = useRef(); ... pole.current.value`. Prostsze, ale bez walidacji na bieżąco i bez łatwego czyszczenia formularza.

## Przykład egzaminacyjny — suwaki koloru

```javascript
function Kolor() {
  const [r, setR] = useState(0);
  const [g, setG] = useState(0);
  const [b, setB] = useState(0);
  return (
    <div>
      <input type="range" min="0" max="255" value={r} onChange={(e) => setR(Number(e.target.value))} />
      <input type="range" min="0" max="255" value={g} onChange={(e) => setG(Number(e.target.value))} />
      <input type="range" min="0" max="255" value={b} onChange={(e) => setB(Number(e.target.value))} />
      <div style={{ width: 200, height: 100, backgroundColor: `rgb(${r}, ${g}, ${b})` }} />
      <p>rgb({r}, {g}, {b})</p>
    </div>
  );
}
```

## Na egzaminie

- `onClick={funkcja}` — przekaż funkcję, nie wynik wywołania; z parametrem: `onClick={() => f(x)}`.
- Pole kontrolowane: `value={stan}` + `onChange={(e) => setStan(e.target.value)}`; checkbox: `checked`.
- Formularz: `onSubmit` + **`e.preventDefault()`**.
- Błędy walidacji w stanie, wyświetlane warunkowo przy polach.
- Wartość z inputa to napis — `Number(...)` przed obliczeniami.

## Sprawdź się

1. Co jest nie tak w `<button onClick={zapisz()}>Zapisz</button>`?
2. Dlaczego w `onSubmit` wywołuje się `e.preventDefault()`?
3. Jak odczytać stan zaznaczenia checkboxa w `onChange`?
4. Pole `<input type="number">` ma wartość 5, a `wynik = e.target.value + 1` daje `"51"`. Dlaczego i jak poprawić?
5. Zapisz warunek wyświetlający komunikat `bledy.email` tylko wtedy, gdy istnieje.

**Odpowiedzi:** 1. `zapisz()` wywoła się od razu przy renderowaniu, a do `onClick` trafi jej wynik; poprawnie `onClick={zapisz}`. 2. Żeby przeglądarka nie wysłała formularza w tradycyjny sposób i nie przeładowała strony (utrata stanu aplikacji). 3. `e.target.checked`. 4. `value` jest napisem, więc `+` skleja tekst; `Number(e.target.value) + 1`. 5. `{bledy.email && <p className="blad">{bledy.email}</p>}`.
