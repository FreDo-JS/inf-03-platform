**W skrócie:** aplikacja React to **SPA** — jedna strona HTML, której zawartość podmienia JavaScript. Żeby mieć wiele „podstron” z własnymi adresami (`/`, `/produkty`, `/produkty/5`, `/kontakt`), używa się **routera** — najczęściej biblioteki **React Router** (`npm install react-router-dom`). Router dopasowuje adres w pasku przeglądarki do **trasy (`Route`)** i wyświetla przypisany komponent, a linki **`Link`/`NavLink`** zmieniają adres **bez przeładowania** strony. Działają przyciski „Wstecz/Dalej”, zakładki i udostępnianie linków.

## Instalacja i konfiguracja

```bash
npm install react-router-dom
```

```javascript
// main.jsx / index.js
import { BrowserRouter } from "react-router-dom";

root.render(
  <BrowserRouter>
    <App />
  </BrowserRouter>
);
```

```javascript
// App.jsx
import { Routes, Route, Link, NavLink } from "react-router-dom";
import Start from "./strony/Start";
import Produkty from "./strony/Produkty";
import Produkt from "./strony/Produkt";
import Kontakt from "./strony/Kontakt";
import NieZnaleziono from "./strony/NieZnaleziono";

function App() {
  return (
    <>
      <nav>
        <NavLink to="/">Start</NavLink>
        <NavLink to="/produkty">Produkty</NavLink>
        <NavLink to="/kontakt">Kontakt</NavLink>
      </nav>

      <main>
        <Routes>
          <Route path="/" element={<Start />} />
          <Route path="/produkty" element={<Produkty />} />
          <Route path="/produkty/:id" element={<Produkt />} />   {/* parametr w adresie */}
          <Route path="/kontakt" element={<Kontakt />} />
          <Route path="*" element={<NieZnaleziono />} />         {/* każdy inny adres — 404 */}
        </Routes>
      </main>
    </>
  );
}
```

| Element | Rola |
|---|---|
| `BrowserRouter` | obejmuje aplikację, korzysta z historii przeglądarki (History API) |
| `Routes` | wybiera **pierwszą pasującą** trasę |
| `Route path element` | adres → komponent |
| `Link to` | link wewnętrzny bez przeładowania strony |
| `NavLink` | `Link` z klasą `active` dla bieżącej strony (podświetlenie w menu) |
| `Navigate` | przekierowanie w JSX |
| `Outlet` | miejsce na trasę zagnieżdżoną |

**Nie używaj `<a href="/kontakt">`** do nawigacji wewnętrznej — przeładowuje całą aplikację i gubi stan. `<a>` tylko do adresów zewnętrznych.

## Parametry w adresie

```javascript
import { useParams, Link } from "react-router-dom";

function Produkty() {
  const produkty = [{ id: 1, nazwa: "Mysz" }, { id: 2, nazwa: "Klawiatura" }];
  return (
    <ul>
      {produkty.map((p) => (
        <li key={p.id}><Link to={`/produkty/${p.id}`}>{p.nazwa}</Link></li>
      ))}
    </ul>
  );
}

function Produkt() {
  const { id } = useParams();            // z adresu /produkty/:id — zawsze NAPIS
  const [produkt, setProdukt] = useState(null);

  useEffect(() => {
    fetch(`/api/produkty/${id}`)
      .then((r) => r.json())
      .then(setProdukt);
  }, [id]);                              // ponowne pobranie przy zmianie id

  if (!produkt) return <p>Ładowanie...</p>;
  return <h2>{produkt.nazwa}</h2>;
}
```

### Parametry zapytania (query string)

```javascript
import { useSearchParams } from "react-router-dom";

function Szukaj() {
  const [params, setParams] = useSearchParams();
  const fraza = params.get("q") ?? "";             // /szukaj?q=mysz
  return <input value={fraza} onChange={(e) => setParams({ q: e.target.value })} />;
}
```

## Nawigacja z kodu

```javascript
import { useNavigate } from "react-router-dom";

function Logowanie() {
  const navigate = useNavigate();
  const zaloguj = async (e) => {
    e.preventDefault();
    // ... sprawdzenie danych
    navigate("/panel");                 // przejście po udanym logowaniu
    // navigate(-1);                    // wstecz
    // navigate("/", { replace: true }); // bez wpisu w historii
  };
  return <form onSubmit={zaloguj}>{/* ... */}</form>;
}
```

`useLocation()` zwraca bieżący adres (`pathname`, `search`, `state`).

## Układ wspólny i trasy zagnieżdżone

```javascript
function Uklad() {
  return (
    <>
      <header>Mój sklep</header>
      <nav>{/* NavLinki */}</nav>
      <Outlet />                         {/* tu pojawi się podstrona */}
      <footer>© 2026</footer>
    </>
  );
}

<Routes>
  <Route path="/" element={<Uklad />}>
    <Route index element={<Start />} />              {/* "/" */}
    <Route path="produkty" element={<Produkty />} /> {/* "/produkty" */}
    <Route path="panel" element={<Panel />}>
      <Route path="zamowienia" element={<Zamowienia />} />   {/* "/panel/zamowienia" */}
    </Route>
  </Route>
</Routes>
```

## Trasy chronione (wymagające logowania)

```javascript
function Chroniona({ children }) {
  const { uzytkownik } = useAuth();           // np. z kontekstu
  if (!uzytkownik) return <Navigate to="/logowanie" replace />;
  return children;
}

<Route path="/panel" element={<Chroniona><Panel /></Chroniona>} />
```

To tylko **wygoda interfejsu** — dane z panelu i tak musi chronić **serwer** (API sprawdza token przy każdym żądaniu).

## Styl aktywnego linku

```javascript
<NavLink to="/kontakt" className={({ isActive }) => (isActive ? "link aktywny" : "link")}>
  Kontakt
</NavLink>
```

## Odświeżenie strony na serwerze

Przy wdrożeniu SPA wejście bezpośrednio na `/produkty/5` trafia do **serwera**, który nie ma takiego pliku → 404. Serwer trzeba skonfigurować tak, by każdy nieznany adres zwracał `index.html` (*fallback*), a dalej trasę obsłuży router. Alternatywa bez konfiguracji: `HashRouter` (adresy `/#/produkty`).

## Inne rozwiązania

- **Next.js** — framework na Reakcie z routingiem opartym na plikach (`app/produkty/page.jsx`) i renderowaniem po stronie serwera,
- **Angular** — wbudowany `RouterModule`, `routerLink`, `router-outlet`,
- **Vue** — Vue Router.

## Aplikacja wielostronicowa (MPA) a SPA

| | MPA (klasyczna) | SPA (React z routerem) |
|---|---|---|
| Przejście między stronami | serwer zwraca nowy dokument HTML | JavaScript podmienia widok |
| Przeładowanie | tak | nie |
| Pierwsze ładowanie | szybkie | wolniejsze (cały JS) |
| Kolejne przejścia | wolniejsze | bardzo szybkie |
| SEO | łatwe | wymaga dodatkowych zabiegów (SSR, prerendering) |
| Przykład | PHP, ASP.NET MVC | React, Angular, Vue |

## Na egzaminie

- `npm install react-router-dom`; aplikacja w `BrowserRouter`.
- `Routes` + `Route path="/x" element={<X />}`; `path="*"` — strona 404.
- Linki wewnętrzne: `Link to` / `NavLink` (nie `a href`).
- Parametr `:id` w ścieżce → `useParams()`; przejście z kodu → `useNavigate()`.
- Wspólny układ: trasa nadrzędna z `Outlet`.

## Sprawdź się

1. Dlaczego w aplikacji React do nawigacji wewnętrznej używa się `Link`, a nie `a href`?
2. Zapisz trasę wyświetlającą komponent `Uczen` pod adresem `/uczniowie/12` (dla dowolnego numeru).
3. Jak w komponencie `Uczen` odczytać numer z adresu?
4. Jak po poprawnym zapisaniu formularza przenieść użytkownika na stronę `/lista`?
5. Do czego służy trasa `path="*"`?

**Odpowiedzi:** 1. `a href` przeładowuje całą stronę (utrata stanu, wolniej), `Link` zmienia adres i widok bez przeładowania. 2. `<Route path="/uczniowie/:id" element={<Uczen />} />`. 3. `const { id } = useParams();` (wartość jest napisem — w razie potrzeby `Number(id)`). 4. `const navigate = useNavigate();` i `navigate("/lista");`. 5. Dopasowuje każdy adres, który nie pasuje do innych tras — wyświetla stronę „nie znaleziono” (404).
