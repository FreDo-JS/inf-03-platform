**W skrócie:** **komponent** w React to funkcja JavaScript, która przyjmuje **props** (właściwości przekazane z zewnątrz, tylko do odczytu) i zwraca JSX. Dane, które zmieniają się w czasie (wpisany tekst, licznik, lista zadań), komponent trzyma w **stanie** tworzonym hookiem **`useState`**: `const [wartosc, setWartosc] = useState(poczatkowa)`. Zmiana stanu przez funkcję `set…` powoduje **ponowne wyrenderowanie** komponentu. Dane płyną **z góry na dół** (rodzic → dziecko przez props), a dziecko informuje rodzica o zdarzeniach przez przekazaną mu **funkcję**.

## Komponent funkcyjny

```javascript
// Powitanie.js
function Powitanie(props) {
  return <h2>Cześć, {props.imie}!</h2>;
}
export default Powitanie;

// krócej — destrukturyzacja props i wartość domyślna
function Powitanie({ imie, wiek = 18 }) {
  return <h2>Cześć, {imie}! Masz {wiek} lat.</h2>;
}
```

```javascript
// App.js
import Powitanie from "./Powitanie";

function App() {
  return (
    <div>
      <Powitanie imie="Ola" wiek={17} />
      <Powitanie imie="Jan" />
    </div>
  );
}
```

Zasady:
- nazwa komponentu **wielką literą**,
- komponent to **czysta funkcja** względem props — nie zmienia ich (props są **tylko do odczytu**),
- liczby, wartości logiczne, obiekty i funkcje przekazuje się w klamrach: `wiek={17}`, `aktywny={true}`, `onUsun={usun}`,
- jeden komponent na plik (zwyczajowo), `export default` i `import`.

### props.children

```javascript
function Karta({ tytul, children }) {
  return (
    <div className="karta">
      <h3>{tytul}</h3>
      {children}
    </div>
  );
}

<Karta tytul="Profil">
  <p>Treść karty</p>
  <button>Edytuj</button>
</Karta>
```

## Stan — useState

```javascript
import { useState } from "react";

function Licznik() {
  const [licznik, setLicznik] = useState(0);   // [aktualna wartość, funkcja zmieniająca]

  return (
    <div>
      <p>Kliknięto {licznik} razy</p>
      <button onClick={() => setLicznik(licznik + 1)}>+1</button>
      <button onClick={() => setLicznik(0)}>Zeruj</button>
    </div>
  );
}
```

Najważniejsze zasady:

1. **Nie zmieniaj stanu bezpośrednio** — `licznik++` albo `lista.push(x)` nie odświeży widoku. Zawsze `setLicznik(...)`.
2. Zmiana stanu jest **asynchroniczna** — tuż po `setLicznik(licznik + 1)` zmienna `licznik` ma jeszcze starą wartość.
3. Gdy nowy stan zależy od poprzedniego — **forma funkcyjna**: `setLicznik(prev => prev + 1)`.
4. Hooki wywołuje się **na najwyższym poziomie** komponentu — nie w pętli, warunku ani zagnieżdżonej funkcji.

```javascript
// trzy kliknięcia w jednym zdarzeniu
setLicznik(licznik + 1); setLicznik(licznik + 1);          // +1 (obie widzą tę samą wartość)
setLicznik(p => p + 1); setLicznik(p => p + 1);            // +2
```

### Stan z obiektem i tablicą — zawsze nowa kopia

```javascript
const [osoba, setOsoba] = useState({ imie: "", wiek: 0 });
setOsoba({ ...osoba, imie: "Ola" });                       // spread — kopia z jedną zmianą

const [zadania, setZadania] = useState([]);
setZadania([...zadania, { id: Date.now(), tekst: "Nowe", zrobione: false }]);   // dodanie
setZadania(zadania.filter((z) => z.id !== id));                                 // usunięcie
setZadania(zadania.map((z) => z.id === id ? { ...z, zrobione: !z.zrobione } : z)); // zmiana
```

React porównuje **referencje** — modyfikacja tej samej tablicy (`push`, `splice`, `sort`) nie zostanie zauważona.

## Przepływ danych — rodzic i dziecko

```javascript
function ListaZadan() {
  const [zadania, setZadania] = useState([
    { id: 1, tekst: "Nauczyć się Reacta", zrobione: false },
  ]);

  const przelacz = (id) =>
    setZadania(zadania.map((z) => (z.id === id ? { ...z, zrobione: !z.zrobione } : z)));
  const usun = (id) => setZadania(zadania.filter((z) => z.id !== id));

  return (
    <ul>
      {zadania.map((z) => (
        <Zadanie key={z.id} zadanie={z} onPrzelacz={przelacz} onUsun={usun} />
      ))}
    </ul>
  );
}

function Zadanie({ zadanie, onPrzelacz, onUsun }) {
  return (
    <li style={{ textDecoration: zadanie.zrobione ? "line-through" : "none" }}>
      <input type="checkbox" checked={zadanie.zrobione} onChange={() => onPrzelacz(zadanie.id)} />
      {zadanie.tekst}
      <button onClick={() => onUsun(zadanie.id)}>Usuń</button>
    </li>
  );
}
```

- **Stan trzymaj w najbliższym wspólnym rodzicu** komponentów, które go potrzebują („podnoszenie stanu”, *lifting state up*).
- Dziecko nie zmienia danych rodzica — wywołuje przekazaną funkcję (`onUsun`).

### Klucze (key) w listach

Każdy element listy z `map` potrzebuje unikalnego, **stałego** atrybutu `key` (najlepiej id z danych). Indeks tablicy jako klucz psuje stan przy usuwaniu i sortowaniu elementów. Brak klucza — ostrzeżenie w konsoli.

## Inne podstawowe hooki

| Hook | Do czego |
|---|---|
| `useState` | stan lokalny |
| `useEffect` | efekty uboczne: pobranie danych, timer, nasłuch zdarzeń, zapis do `localStorage` |
| `useRef` | odwołanie do elementu DOM (fokus) lub wartość bez ponownego renderowania |
| `useContext` | dane współdzielone bez przekazywania przez wiele poziomów (motyw, zalogowany użytkownik) |
| `useMemo`, `useCallback` | zapamiętanie kosztownych obliczeń / funkcji |
| `useReducer` | złożony stan zmieniany akcjami |

```javascript
import { useEffect, useRef, useState } from "react";

function Zegar() {
  const [czas, setCzas] = useState(new Date());
  useEffect(() => {
    const id = setInterval(() => setCzas(new Date()), 1000);
    return () => clearInterval(id);          // sprzątanie przy usunięciu komponentu
  }, []);                                    // [] — tylko po pierwszym renderze
  return <p>{czas.toLocaleTimeString()}</p>;
}

function Wyszukiwarka() {
  const pole = useRef(null);
  useEffect(() => pole.current.focus(), []);
  return <input ref={pole} placeholder="Szukaj..." />;
}
```

Tablica zależności `useEffect`: brak — po każdym renderze; `[]` — raz po zamontowaniu; `[x, y]` — gdy zmieni się `x` lub `y`.

## Renderowanie warunkowe

```javascript
{blad && <p className="blad">{blad}</p>}
{ladowanie ? <Spinner /> : <Tabela dane={dane} />}
{lista.length === 0 ? <p>Brak elementów</p> : <Lista elementy={lista} />}
```

Pułapka: `{liczba && <p>…</p>}` przy `liczba = 0` wyświetli **0**. Bezpieczniej `{liczba > 0 && …}`.

## Komponenty klasowe (dla rozpoznania)

Starszy zapis, spotykany w dawnym kodzie:

```javascript
class Licznik extends React.Component {
  state = { licznik: 0 };
  render() {
    return <button onClick={() => this.setState({ licznik: this.state.licznik + 1 })}>
      {this.state.licznik}
    </button>;
  }
}
```

Nowy kod pisze się funkcjami i hookami.

## Na egzaminie

- Komponent = funkcja zwracająca JSX, nazwa wielką literą.
- **props** — dane od rodzica, tylko do odczytu; **state** — dane komponentu, zmienne.
- `const [x, setX] = useState(poczatkowa);` — zmiana tylko przez `setX`.
- Tablice/obiekty w stanie: nowa kopia (`...spread`, `map`, `filter`).
- Listy: `map` + unikalny `key`.

## Sprawdź się

1. Czym różnią się props od stanu?
2. Dlaczego kod `zadania.push(nowe); setZadania(zadania);` może nie odświeżyć widoku? Jak go poprawić?
3. Zapisz komponent `Przycisk`, który wyświetla tekst przekazany w props `etykieta`.
4. Po co przy liście elementów atrybut `key`?
5. Jak przekazać z komponentu rodzica funkcję, którą dziecko wywoła po kliknięciu?

**Odpowiedzi:** 1. Props przekazuje rodzic i komponent ich nie zmienia; stan należy do komponentu i zmienia się przez funkcję `set…`, co powoduje ponowne renderowanie. 2. Bo to ta sama tablica (ta sama referencja) — React nie widzi zmiany; poprawnie `setZadania([...zadania, nowe]);`. 3. `function Przycisk({ etykieta }) { return <button>{etykieta}</button>; }`. 4. Pozwala Reactowi rozpoznać, który element listy się zmienił, dodał lub usunął, i poprawnie zaktualizować DOM. 5. Przez props, np. `<Dziecko onKlik={obsluz} />`, a w dziecku `onClick={onKlik}`.
