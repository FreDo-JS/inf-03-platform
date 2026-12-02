-- =============================================================================
-- 045_backend_node_express.sql — INF.04, dział „Zaawansowane aplikacje webowe (React)”,
-- temat 6: backend w Node.js + Express zamiast ASP.NET Core Web API.
--
-- Uruchom po 041_teoria_inf04_desktop_inf04_mobile_inf04_web.sql.
--
-- PLIK GENEROWANY: node scripts/teoria/backend-node.mjs
-- Treść notatki: scripts/teoria/inf04-web/inf04-backend-aspnet.md (to samo źródło co w 041).
--
-- Identyfikator podtematu zostaje bez zmian (postęp klas jest do niego przypięty).
-- Notatka jest podmieniana tylko wtedy, gdy to wciąż opracowanie o ASP.NET z 041;
-- tekst poprawiony przez nauczyciela zostaje nietknięty. Można uruchamiać wielokrotnie.
-- =============================================================================

update categories
set description = replace(description, 'backend ASP.NET Core', 'backend w Node.js i Express')
where id = 'inf04-web' and description like '%backend ASP.NET Core%';

update subtopics
set title = 'Backend w Node.js i Express — serwer WWW, REST API i komunikacja z frontendem'
where id = 'inf04-backend-aspnet'
  and title = 'Backend w ASP.NET Core Web API i komunikacja z frontendem';

update subtopic_links
set label = 'Express — pierwsze kroki (Hello world, routing)',
    url = 'https://expressjs.com/en/starter/hello-world.html'
where subtopic_id = 'inf04-backend-aspnet'
  and url = 'https://learn.microsoft.com/en-us/aspnet/core/web-api/';

insert into subtopic_links (subtopic_id, label, url, sort_order)
select s.id, l.label, l.url, l.sort_order
from (values
  ('Express — middleware',                  'https://expressjs.com/en/guide/using-middleware.html', 1),
  ('Node.js — dokumentacja (Learn)',        'https://nodejs.org/en/learn', 2)
) as l(label, url, sort_order)
join subtopics s on s.id = 'inf04-backend-aspnet'
where not exists (select 1 from subtopic_links x where x.subtopic_id = s.id and x.url = l.url);

update subtopic_notes
set content_md = $t0$**W skrócie:** **Node.js** to środowisko uruchomieniowe, które wykonuje JavaScript **poza przeglądarką** — na serwerze. **Express** to najpopularniejsza biblioteka do budowy serwera WWW w Node.js: pozwala w kilku linijkach powiedzieć „na żądanie `GET /api/produkty` odpowiedz taką listą w JSON”. Tak powstaje **backend** — **REST API**, z którego korzysta frontend (React, Angular, aplikacja mobilna). Najważniejsze pojęcia: **trasa** (metoda HTTP + ścieżka), obiekty **`req`** (żądanie) i **`res`** (odpowiedź), **middleware** (funkcje, przez które po kolei przechodzi każde żądanie), **kody statusu** HTTP oraz **CORS**, bez którego React z innego portu nie odczyta odpowiedzi.

## Pojęcia

| Pojęcie | Co znaczy |
|---|---|
| **Node.js** | silnik JavaScriptu (V8) poza przeglądarką; ma dostęp do plików, sieci, procesów — nie ma `document` ani `window` |
| **npm** | menedżer pakietów Node; `package.json` opisuje projekt i jego zależności, pakiety lądują w `node_modules` |
| **Express** | biblioteka do serwerów HTTP: trasy, middleware, odpowiedzi JSON |
| **trasa (route)** | metoda HTTP + ścieżka + funkcja obsługi, np. `app.get("/api/produkty", ...)` |
| **`req`** | żądanie: `req.params` (z adresu `/:id`), `req.query` (po `?`), `req.body` (treść, np. JSON), `req.headers` |
| **`res`** | odpowiedź: `res.json(...)`, `res.send(...)`, `res.status(404)`, `res.sendStatus(204)` |
| **middleware** | funkcja `(req, res, next)` wykonywana przed trasą: parsowanie JSON, logowanie, CORS, sprawdzanie logowania |
| **`next()`** | „przekaż żądanie dalej”; `next(blad)` przeskakuje do obsługi błędów |
| **REST** | styl API: zasób w adresie (`/api/produkty/5`), czynność w metodzie (GET, POST, PUT, DELETE) |
| **port** | „numer drzwi” serwera na komputerze; Express zwykle 3000 lub 5000, React (Vite) 5173, CRA 3000 |
| **CORS** | zgoda serwera na odczyt odpowiedzi przez stronę z innego pochodzenia (schemat + domena + port) |

## Przygotowanie projektu

```bash
node -v                      # czy Node jest zainstalowany (wersja LTS)
mkdir sklep-api && cd sklep-api
npm init -y                  # tworzy package.json
npm install express cors     # biblioteki serwera
node --watch server.js       # uruchomienie z restartem po każdej zmianie pliku
```

W `package.json` warto dopisać dwie rzeczy: `"type": "module"` (żeby używać `import` zamiast `require`) i skrypty uruchomieniowe:

```json
{
  "name": "sklep-api",
  "type": "module",
  "scripts": {
    "start": "node server.js",
    "dev": "node --watch server.js"
  },
  "dependencies": { "cors": "^2.8.5", "express": "^5.1.0" }
}
```

Teraz `npm run dev` uruchamia serwer w trybie deweloperskim. Katalogu `node_modules` **nie** wrzuca się do repozytorium (`.gitignore`) — odtworzy go `npm install` na podstawie `package.json`.

## Najprostszy serwer WWW

```javascript
// server.js
import express from "express";

const app = express();          // tworzy aplikację (serwer)
const PORT = 3000;

// trasa: GET http://localhost:3000/
app.get("/", (req, res) => {
  res.send("Witaj na serwerze Express!");
});

// trasa z JSON-em
app.get("/api/czas", (req, res) => {
  res.json({ teraz: new Date().toISOString() });
});

app.listen(PORT, () => {
  console.log(`Serwer działa na http://localhost:${PORT}`);
});
```

Co tu się dzieje, krok po kroku:

1. `express()` tworzy obiekt aplikacji.
2. `app.get(ścieżka, funkcja)` rejestruje **trasę**: gdy przyjdzie żądanie GET na tę ścieżkę, Express wywoła funkcję z `req` i `res`.
3. Funkcja **musi odpowiedzieć** (`res.send`, `res.json`, `res.sendStatus`…) — inaczej przeglądarka czeka w nieskończoność.
4. `app.listen(PORT)` otwiera port i serwer zaczyna nasłuchiwać. Proces Node **nie kończy się** — działa, dopóki go nie zatrzymasz (Ctrl+C).

`res.send("tekst")` wysyła tekst/HTML, `res.json(obiekt)` zamienia obiekt na JSON i ustawia nagłówek `Content-Type: application/json`.

## REST API — pełny przykład CRUD

```javascript
// server.js
import express from "express";
import cors from "cors";

const app = express();
app.use(cors({ origin: ["http://localhost:5173", "http://localhost:3001"] }));
app.use(express.json());                 // bez tego req.body jest undefined

let produkty = [
  { id: 1, nazwa: "Mysz", cena: 49.99 },
  { id: 2, nazwa: "Klawiatura", cena: 129 },
];
let nastepneId = 3;

// GET /api/produkty?max=100 — lista (z opcjonalnym filtrem)
app.get("/api/produkty", (req, res) => {
  const max = Number(req.query.max);
  const wynik = Number.isFinite(max) ? produkty.filter((p) => p.cena <= max) : produkty;
  res.json(wynik);
});

// GET /api/produkty/2 — jeden produkt
app.get("/api/produkty/:id", (req, res) => {
  const p = produkty.find((x) => x.id === Number(req.params.id));
  if (!p) return res.status(404).json({ blad: "Nie ma takiego produktu" });
  res.json(p);
});

// POST /api/produkty — dodanie (dane w treści żądania)
app.post("/api/produkty", (req, res) => {
  const { nazwa, cena } = req.body ?? {};
  if (typeof nazwa !== "string" || nazwa.trim().length < 2 || typeof cena !== "number" || cena < 0) {
    return res.status(400).json({ blad: "Podaj nazwę (min. 2 znaki) i cenę ≥ 0" });
  }
  const nowy = { id: nastepneId++, nazwa: nazwa.trim(), cena };
  produkty.push(nowy);
  res.status(201).json(nowy);            // 201 Created + utworzony obiekt
});

// PUT /api/produkty/2 — zmiana
app.put("/api/produkty/:id", (req, res) => {
  const p = produkty.find((x) => x.id === Number(req.params.id));
  if (!p) return res.status(404).json({ blad: "Nie ma takiego produktu" });
  const { nazwa, cena } = req.body ?? {};
  if (typeof nazwa === "string") p.nazwa = nazwa.trim();
  if (typeof cena === "number" && cena >= 0) p.cena = cena;
  res.json(p);
});

// DELETE /api/produkty/2 — usunięcie
app.delete("/api/produkty/:id", (req, res) => {
  const przed = produkty.length;
  produkty = produkty.filter((x) => x.id !== Number(req.params.id));
  if (produkty.length === przed) return res.status(404).json({ blad: "Nie ma takiego produktu" });
  res.sendStatus(204);                   // 204 No Content — sukces bez treści
});

app.listen(3000, () => console.log("API: http://localhost:3000/api/produkty"));
```

Dane trzymane w tablicy **znikają po restarcie** serwera — w prawdziwej aplikacji zastępuje ją baza danych (niżej).

| Żądanie | Znaczenie | Typowa odpowiedź |
|---|---|---|
| `GET /api/produkty` | pobierz listę | 200 + tablica JSON |
| `GET /api/produkty/5` | pobierz jeden | 200 albo 404 |
| `POST /api/produkty` | utwórz | 201 + nowy obiekt, 400 przy złych danych |
| `PUT /api/produkty/5` | zmień | 200 (lub 204), 404 |
| `DELETE /api/produkty/5` | usuń | 204, 404 |

Pamiętaj: wszystko, co przychodzi w `req.params` i `req.query`, jest **tekstem** — `"5"`, nie `5`. Stąd `Number(req.params.id)` przed porównaniem z `===`.

## Middleware — jak żądanie przechodzi przez serwer

Każde żądanie idzie **po kolei** przez funkcje zarejestrowane `app.use(...)` i trasy — w **kolejności zapisu w pliku**. Middleware może: zmienić `req`/`res`, zakończyć żądanie odpowiedzią albo wywołać `next()` i oddać je dalej.

```javascript
// własny middleware — loguje każde żądanie
app.use((req, res, next) => {
  console.log(new Date().toLocaleTimeString(), req.method, req.url);
  next();                                // bez next() żądanie utknie tutaj
});

app.use(express.json());                 // parsuje JSON z treści do req.body
app.use(express.static("public"));       // pliki z katalogu public: /index.html, /style.css

// middleware tylko dla wybranej trasy — prosta „bramka”
function tylkoAdmin(req, res, next) {
  if (req.headers["x-rola"] !== "admin") return res.status(403).json({ blad: "Brak uprawnień" });
  next();
}
app.delete("/api/produkty/:id", tylkoAdmin, (req, res) => { /* ... */ });

// na końcu: nieznany adres → 404
app.use((req, res) => res.status(404).json({ blad: "Nie znaleziono" }));

// obsługa błędów — rozpoznawana po CZTERECH parametrach
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ blad: "Błąd serwera" });   // bez szczegółów technicznych dla klienta
});
```

Wniosek z kolejności: `express.json()` musi być **przed** trasami, które czytają `req.body`; obsługa 404 i błędów — **po** wszystkich trasach. W Express 5 błąd rzucony w funkcji `async` (np. odrzucona obietnica z bazy) sam trafia do obsługi błędów.

## Router — porządek w większym projekcie

```javascript
// routes/produkty.js
import { Router } from "express";
const router = Router();

router.get("/", (req, res) => res.json([]));          // GET /api/produkty
router.get("/:id", (req, res) => res.json({ id: req.params.id }));

export default router;

// server.js
import produktyRouter from "./routes/produkty.js";
app.use("/api/produkty", produktyRouter);             // prefiks dla całego routera
```

## Połączenie z bazą danych (MySQL)

```javascript
// npm install mysql2
import mysql from "mysql2/promise";

const db = mysql.createPool({
  host: "localhost", user: "root", password: process.env.DB_HASLO, database: "sklep",
});

app.get("/api/produkty/:id", async (req, res) => {
  const [wiersze] = await db.query("SELECT id, nazwa, cena FROM produkty WHERE id = ?", [req.params.id]);
  if (wiersze.length === 0) return res.status(404).json({ blad: "Nie ma takiego produktu" });
  res.json(wiersze[0]);
});
```

Znak **`?`** to **parametr** — wartość jest przekazywana osobno, a nie doklejana do treści zapytania. To chroni przed **SQL injection**. Nigdy: `db.query("... WHERE id = " + req.params.id)`. Hasła i klucze trzymaj w **zmiennych środowiskowych** (`process.env`), nie w kodzie.

## Komunikacja z frontendem (React)

```javascript
// React — pobranie listy
useEffect(() => {
  fetch("http://localhost:3000/api/produkty")
    .then((odp) => odp.json())
    .then(setProdukty)
    .catch(() => setBlad("Serwer nie odpowiada"));
}, []);

// React — wysłanie formularza
const odp = await fetch("http://localhost:3000/api/produkty", {
  method: "POST",
  headers: { "Content-Type": "application/json" },     // bez tego express.json() nie odczyta treści
  body: JSON.stringify({ nazwa: "Mysz", cena: 49.99 }),
});
if (!odp.ok) {
  const { blad } = await odp.json();
  alert(blad);
}
```

**CORS** (Cross-Origin Resource Sharing): przeglądarka blokuje odczyt odpowiedzi z innego **pochodzenia**. `http://localhost:5173` (React) i `http://localhost:3000` (Express) różnią się portem, więc to **różne pochodzenia**. Rozwiązania:

- w Expressie pakiet `cors`: `app.use(cors({ origin: "http://localhost:5173" }))` — serwer dodaje nagłówek `Access-Control-Allow-Origin`;
- w trakcie developmentu **proxy** w Vite (`server.proxy` w `vite.config.js`: `"/api": "http://localhost:3000"`) — wtedy w React piszesz po prostu `fetch("/api/produkty")`.

Błąd CORS widać **w konsoli przeglądarki**, a nie na serwerze — serwer odpowiedział poprawnie, tylko przeglądarka nie oddała odpowiedzi skryptowi.

## Typowe błędy

| Objaw | Przyczyna |
|---|---|
| `req.body` jest `undefined` | brak `app.use(express.json())` albo brak nagłówka `Content-Type: application/json` w `fetch` |
| przeglądarka „kręci się” bez końca | trasa nie wywołała `res.send/json` ani `next()` |
| `Cannot GET /api/produkt` | literówka w ścieżce albo inna metoda (trasa jest `post`, a wysyłasz GET) |
| `EADDRINUSE: address already in use :::3000` | port zajęty — inny serwer już działa; zatrzymaj go albo zmień port |
| `Cannot use import statement outside a module` | brak `"type": "module"` w `package.json` |
| `Error [ERR_HTTP_HEADERS_SENT]` | dwie odpowiedzi na jedno żądanie — zabrakło `return` przed `res.status(404)...` |
| błąd CORS w konsoli | brak `cors()` w serwerze albo źle wpisany `origin` (inny port) |

## Na egzaminie

- Uruchomienie: `npm init -y`, `npm install express`, `node server.js` (lub `node --watch`); serwer na porcie podanym w `app.listen`.
- Szkielet: `const app = express()` → `app.use(express.json())` → trasy `app.get/post/put/delete` → `app.listen(port)`.
- Parametry: `req.params.id` (z `/:id`), `req.query.x` (z `?x=`), `req.body` (JSON) — z adresu zawsze przychodzi **tekst**.
- Odpowiedzi: `res.json()` 200, `res.status(201).json()` po utworzeniu, `res.sendStatus(204)` po usunięciu, `400` złe dane, `404` brak zasobu, `500` błąd serwera.
- Kolejność middleware ma znaczenie; obsługa błędów ma **4** parametry `(err, req, res, next)`.
- Frontend na innym porcie → **CORS** (`cors()`) albo proxy dewelopera.
- Zapytania SQL tylko z parametrami `?`.

## Sprawdź się

1. Napisz trasę, która dla `GET /api/uczniowie/7` zwróci ucznia o id 7 albo 404.
2. Serwer ma trasę `POST /api/produkty`, ale `req.body` zawsze jest `undefined`. Podaj dwie możliwe przyczyny.
3. Jaki kod statusu i jaką metodą `res` zwrócisz po poprawnym dodaniu nowego zasobu?
4. React na porcie 5173 dostaje w konsoli błąd CORS przy `fetch("http://localhost:3000/api/produkty")`. Co trzeba dodać w serwerze?
5. Czym różni się `req.params` od `req.query`? Podaj przykład adresu dla każdego.
6. Dlaczego middleware obsługujący 404 umieszcza się na samym końcu, po wszystkich trasach?
7. Co jest nie tak z zapytaniem `db.query("SELECT * FROM uczniowie WHERE id = " + req.params.id)`?

**Odpowiedzi:** 1. `app.get("/api/uczniowie/:id", (req, res) => { const u = uczniowie.find((x) => x.id === Number(req.params.id)); if (!u) return res.status(404).json({ blad: "Brak ucznia" }); res.json(u); });` 2. Brak `app.use(express.json())` przed trasą albo `fetch` nie wysyła nagłówka `Content-Type: application/json` (lub treść nie jest przepuszczona przez `JSON.stringify`). 3. 201 Created — `res.status(201).json(nowy)`. 4. Middleware CORS: `npm install cors`, `app.use(cors({ origin: "http://localhost:5173" }))` (przed trasami). 5. `req.params` to fragmenty ścieżki zdefiniowane w trasie (`/api/produkty/:id` → `/api/produkty/5`, `req.params.id === "5"`), `req.query` to parametry po znaku zapytania (`/api/produkty?max=100` → `req.query.max === "100"`). 6. Middleware wykonują się w kolejności zapisu — 404 na początku przechwyciłoby każde żądanie, zanim dotrze do właściwej trasy. 7. Dane użytkownika są doklejane do treści SQL — możliwy SQL injection; trzeba użyć parametru: `db.query("SELECT * FROM uczniowie WHERE id = ?", [req.params.id])`.$t0$
where subtopic_id = 'inf04-backend-aspnet'
  and content_md like '**W skrócie:** **ASP.NET Core Web API**%';
