**W skrócie:** **React** to biblioteka JavaScript do budowania interfejsów z **komponentów**. Projekt tworzy się narzędziem (**Vite**: `npm create vite@latest`, starsze **Create React App**: `npx create-react-app`), które przygotowuje strukturę, zależności i **serwer deweloperski** z automatycznym odświeżaniem. W Create React App serwer startuje poleceniem **`npm start`** na porcie **3000** (`http://localhost:3000`), w Vite — **`npm run dev`** na porcie **5173**. Potrzebny jest **Node.js** z menedżerem pakietów **npm**. Kod pisze się w **JSX** — składni łączącej JavaScript ze znacznikami podobnymi do HTML.

## Wymagania

- **Node.js** (wersja LTS) — środowisko uruchamiania JavaScriptu poza przeglądarką; razem z nim instaluje się **npm**.
- Edytor: **Visual Studio Code** (rozszerzenia: ES7+ React snippets, Prettier, ESLint).
- Przeglądarka z narzędziami deweloperskimi (`F12`) i rozszerzeniem **React Developer Tools**.

```bash
node -v      # sprawdzenie wersji Node.js
npm -v       # wersja npm
```

## Tworzenie projektu

**Create React App** (często w materiałach egzaminacyjnych):

```bash
npx create-react-app moja-aplikacja     # nazwa małymi literami, bez spacji
cd moja-aplikacja
npm start                               # serwer deweloperski: http://localhost:3000
```

**Vite** (obecnie zalecany, szybszy):

```bash
npm create vite@latest moja-aplikacja -- --template react
cd moja-aplikacja
npm install                             # pobranie zależności do node_modules
npm run dev                             # http://localhost:5173
```

Zmiana portu: w CRA zmienna środowiskowa `PORT=3001`, w Vite opcja `server.port` w `vite.config.js` albo `npm run dev -- --port 3000`.

## Polecenia npm

| Polecenie | Działanie |
|---|---|
| `npm install` (`npm i`) | instaluje zależności z `package.json` |
| `npm install axios` | dodaje pakiet do projektu |
| `npm install -D eslint` | zależność tylko deweloperska |
| `npm start` | serwer deweloperski (CRA) |
| `npm run dev` | serwer deweloperski (Vite) |
| `npm run build` | **wersja produkcyjna** w katalogu `build/` (CRA) lub `dist/` (Vite) |
| `npm test` | testy (CRA: Jest) |
| `npm run preview` | podgląd wersji produkcyjnej (Vite) |

## Struktura projektu (Create React App)

```text
moja-aplikacja/
├── node_modules/        — pobrane biblioteki (NIE do repozytorium)
├── public/
│   └── index.html       — jedyny plik HTML: zawiera div id="root"
├── src/
│   ├── index.js         — punkt wejścia: montuje komponent App w #root
│   ├── App.js           — główny komponent
│   ├── App.css          — style komponentu
│   └── App.test.js      — przykładowy test
├── package.json         — nazwa, skrypty, zależności
└── package-lock.json    — dokładne wersje zależności
```

W Vite `index.html` leży w katalogu głównym, a punkt wejścia to `src/main.jsx`.

```javascript
// src/index.js
import React from "react";
import ReactDOM from "react-dom/client";
import App from "./App";

const root = ReactDOM.createRoot(document.getElementById("root"));
root.render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
```

```javascript
// src/App.js
import "./App.css";

function App() {
  const imie = "Ola";
  return (
    <div className="App">
      <h1>Witaj, {imie}!</h1>
      <p>2 + 2 = {2 + 2}</p>
    </div>
  );
}

export default App;
```

React to **SPA** (Single Page Application): przeglądarka pobiera jeden plik HTML, a cały interfejs buduje i podmienia JavaScript — bez przeładowania strony.

## JSX — zasady

JSX wygląda jak HTML, ale to JavaScript (kompilowany do wywołań `React.createElement`).

| Zasada | Przykład |
|---|---|
| komponent zwraca **jeden** element nadrzędny (lub fragment) | `<>...</>` |
| `class` → **`className`** | `<div className="karta">` |
| `for` → **`htmlFor`** | `<label htmlFor="imie">` |
| wyrażenia JS w **klamrach** | `{wynik}`, `{a + b}`, `{lista.length}` |
| każdy znacznik **zamknięty** | `<img src={logo} alt="logo" />`, `<br />`, `<input />` |
| atrybuty i zdarzenia w **camelCase** | `onClick`, `onChange`, `tabIndex` |
| styl inline jako **obiekt** | `style={{ color: "red", fontSize: 20 }}` |
| komentarz | `{/* komentarz */}` |
| nazwy komponentów **wielką literą** | `<Licznik />` (małą — traktowane jak znacznik HTML) |

```javascript
function Karta() {
  const zalogowany = true;
  const produkty = ["Mysz", "Klawiatura"];
  return (
    <>
      {zalogowany ? <p>Witaj ponownie</p> : <button>Zaloguj</button>}
      {produkty.length > 0 && <p>Masz {produkty.length} produkty</p>}
      <ul>
        {produkty.map((p) => <li key={p}>{p}</li>)}
      </ul>
    </>
  );
}
```

Instrukcji `if` i `for` nie można wstawić wprost w JSX — używa się operatora `?:`, `&&` i metody `map`.

## Style

- plik CSS importowany w komponencie: `import "./App.css";` (style globalne),
- **CSS Modules**: `import styles from "./Karta.module.css";` → `className={styles.tytul}` (style lokalne),
- styl inline: `style={{ backgroundColor: kolor }}` — właściwości w camelCase, wartości jako napisy lub liczby (px),
- biblioteki: Bootstrap (`npm install bootstrap` + import CSS), Tailwind, MUI.

Obrazy: `import logo from "./logo.png";` i `<img src={logo} alt="Logo" />` albo plik w `public/` i ścieżka `/logo.png`.

## Wersja produkcyjna i wdrożenie

`npm run build` tworzy zoptymalizowane, zminimalizowane pliki statyczne (HTML, JS, CSS). Można je umieścić na dowolnym serwerze WWW lub w usługach typu Netlify, Vercel, GitHub Pages. Serwer deweloperski (`npm start`) **nie** służy do produkcji.

## Narzędzia deweloperskie

- `F12` → **Konsola** (błędy JS, `console.log`), **Sieć** (żądania `fetch`), **Elementy**,
- **React Developer Tools** → zakładki *Components* (drzewo komponentów, props, stan) i *Profiler*,
- błędy kompilacji wyświetlają się w przeglądarce (nakładka) i w terminalu.

## Na egzaminie

- Node.js + npm; projekt: `npx create-react-app nazwa` lub `npm create vite@latest`.
- **`npm start` → port 3000** (CRA); `npm run dev` → 5173 (Vite).
- `npm install` pobiera zależności, `npm run build` — wersja produkcyjna.
- JSX: `className`, `htmlFor`, `{wyrażenie}`, zamknięte znaczniki, jeden element nadrzędny.
- Zrzut ekranu z przeglądarki z adresem `localhost:3000`.

## Sprawdź się

1. Jakim poleceniem uruchomisz serwer deweloperski w projekcie Create React App i pod jakim adresem będzie dostępny?
2. Co zawiera katalog `node_modules` i czy dodaje się go do repozytorium?
3. Jak w JSX nadać elementowi klasę CSS `przycisk`?
4. Popraw błąd: `return (<h1>Tytuł</h1><p>Treść</p>);`.
5. Jak wyświetlić listę napisów z tablicy `imiona` jako elementy `li`?

**Odpowiedzi:** 1. `npm start`, `http://localhost:3000`. 2. Pobrane pakiety (zależności); nie — odtwarza się je poleceniem `npm install` (katalog jest w `.gitignore`). 3. `className="przycisk"`. 4. Opakować w jeden element: `return (<><h1>Tytuł</h1><p>Treść</p></>);`. 5. `{imiona.map((i) => <li key={i}>{i}</li>)}` wewnątrz `ul`.
