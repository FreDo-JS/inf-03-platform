**W skrócie:** HTTP jest **bezstanowy** — serwer nie pamięta poprzednich żądań. Żeby rozpoznać użytkownika między żądaniami (zalogowany, zawartość koszyka), stosuje się **ciasteczka (cookies)** — małe porcje danych, które serwer ustawia nagłówkiem `Set-Cookie`, a przeglądarka odsyła w każdym kolejnym żądaniu. **Sesja** to dane przechowywane **na serwerze**, powiązane z użytkownikiem przez **identyfikator sesji** zapisany w ciasteczku. Alternatywą są **tokeny** (np. JWT) przesyłane w nagłówku. Ciasteczka sesyjne zabezpiecza się flagami **HttpOnly**, **Secure** i **SameSite**.

## Ciasteczka (cookies)

```http
HTTP/1.1 200 OK
Set-Cookie: sesja=a8f3c2...; Path=/; HttpOnly; Secure; SameSite=Lax; Max-Age=3600
Set-Cookie: motyw=ciemny; Path=/; Max-Age=31536000
```

Przeglądarka przy kolejnych żądaniach do tej domeny:

```http
GET /koszyk HTTP/1.1
Cookie: sesja=a8f3c2...; motyw=ciemny
```

| Atrybut | Znaczenie |
|---|---|
| `Expires` / `Max-Age` | czas ważności; bez nich — **ciasteczko sesyjne** (usuwane po zamknięciu przeglądarki) |
| `Domain`, `Path` | do jakich adresów jest wysyłane |
| **`HttpOnly`** | niedostępne dla JavaScriptu (`document.cookie`) — ochrona przed kradzieżą przez **XSS** |
| **`Secure`** | wysyłane tylko przez **HTTPS** |
| **`SameSite`** | `Strict` / `Lax` / `None` — czy wysyłać przy żądaniach z innych stron; ochrona przed **CSRF** |

Ograniczenia: ok. **4 KB** na ciasteczko, limit liczby na domenę, wysyłane z **każdym** żądaniem (zwiększają ruch).

### Ciasteczka w JavaScript

```javascript
document.cookie = "motyw=ciemny; max-age=31536000; path=/; SameSite=Lax";
document.cookie;                                  // "motyw=ciemny; jezyk=pl" — wszystkie naraz
document.cookie = "motyw=; max-age=0; path=/";    // usunięcie
```

Ciasteczek z `HttpOnly` JavaScript nie widzi — i tak ma być dla identyfikatora sesji.

### Rodzaje ciasteczek i prawo

| Rodzaj | Przykład | Zgoda użytkownika |
|---|---|---|
| **niezbędne** | sesja logowania, koszyk, ustawienia bezpieczeństwa | nie wymagana |
| funkcjonalne | język, motyw | zwykle wymagana |
| analityczne | statystyki odwiedzin | **wymagana** |
| marketingowe / śledzące | reklamy, piksele | **wymagana** |
| własne a podmiotów trzecich | ustawione przez naszą domenę / przez cudzą (reklamy) | |

Przepisy (RODO, prawo telekomunikacyjne, dyrektywa ePrivacy) wymagają **świadomej zgody** na ciasteczka inne niż niezbędne — stąd banery zgody, w których odmowa musi być równie łatwa jak akceptacja.

## Sesja po stronie serwera

```text
1. Logowanie: POST /login (login + hasło)
2. Serwer sprawdza dane, tworzy sesję: { id: "a8f3c2...", uzytkownik: 15, rola: "uczen" }
3. Odpowiedź: Set-Cookie: sesja=a8f3c2...; HttpOnly; Secure
4. Kolejne żądania: Cookie: sesja=a8f3c2...
5. Serwer odnajduje sesję po identyfikatorze → wie, kim jest użytkownik
6. Wylogowanie: serwer usuwa sesję, ciasteczko zostaje wyczyszczone
```

- Dane sesji (id użytkownika, rola, koszyk) są **na serwerze** — klient ma tylko losowy identyfikator.
- Identyfikator musi być **długi i losowy** (nie do zgadnięcia).
- Sesja ma **czas wygaśnięcia** (np. 20–30 min bezczynności).
- Po zalogowaniu identyfikator **zmienia się** (ochrona przed *session fixation*).

### Przykłady w różnych technologiach

```php
// PHP
session_start();
$_SESSION['uzytkownik_id'] = 15;
if (!isset($_SESSION['uzytkownik_id'])) { header('Location: login.php'); exit; }
session_destroy();                       // wylogowanie
```

```csharp
// ASP.NET Core
builder.Services.AddSession(o => {
    o.IdleTimeout = TimeSpan.FromMinutes(20);
    o.Cookie.HttpOnly = true;
    o.Cookie.IsEssential = true;
});
app.UseSession();

HttpContext.Session.SetInt32("UzytkownikId", 15);
int? id = HttpContext.Session.GetInt32("UzytkownikId");
HttpContext.Session.Clear();
```

```javascript
// Node.js + Express
app.use(session({
  secret: process.env.SESSION_SECRET,
  resave: false,
  saveUninitialized: false,
  cookie: { httpOnly: true, secure: true, sameSite: "lax", maxAge: 3600_000 },
}));
req.session.uzytkownikId = 15;
req.session.destroy();
```

## Tokeny (JWT) — alternatywa dla sesji

**JWT** (JSON Web Token) to podpisany token z danymi użytkownika: `naglowek.dane.podpis` (Base64URL).

```json
{ "sub": "15", "rola": "uczen", "exp": 1767225600 }
```

| | Sesja (ciasteczko z identyfikatorem) | Token JWT |
|---|---|---|
| Gdzie stan | **na serwerze** | **w tokenie** (serwer tylko weryfikuje podpis) |
| Unieważnienie | łatwe — usunięcie sesji | trudne do czasu wygaśnięcia (krótki czas życia + token odświeżający) |
| Skalowanie | wspólny magazyn sesji dla wielu serwerów | prostsze — serwer bezstanowy |
| Przesyłanie | automatycznie w ciasteczku | zwykle nagłówek `Authorization: Bearer …` |
| Typowe użycie | klasyczne strony, aplikacje z jednym backendem | API dla aplikacji mobilnych i SPA |

Dane w JWT są **tylko zakodowane, nie zaszyfrowane** — każdy może je odczytać. Nie umieszcza się w nich haseł ani danych wrażliwych.

## Pamięć przeglądarki — porównanie

| Mechanizm | Pojemność | Czas życia | Wysyłany do serwera | Dostęp z JS |
|---|---|---|---|---|
| **Cookie** | ~4 KB | do `Expires` lub zamknięcia przeglądarki | **tak**, automatycznie | tak (chyba że `HttpOnly`) |
| **localStorage** | ~5–10 MB | **bezterminowo** | nie | tak |
| **sessionStorage** | ~5 MB | do zamknięcia **karty** | nie | tak |
| IndexedDB | duża | bezterminowo | nie | tak (asynchronicznie) |

```javascript
localStorage.setItem("koszyk", JSON.stringify(koszyk));
const k = JSON.parse(localStorage.getItem("koszyk") ?? "[]");
sessionStorage.setItem("krok", "2");
localStorage.removeItem("koszyk");
```

**Tokenów logowania nie trzyma się w `localStorage`**, gdy da się tego uniknąć — każdy skrypt na stronie (także wstrzyknięty przez XSS) może je odczytać. Bezpieczniej: ciasteczko `HttpOnly; Secure; SameSite`.

## Zagrożenia

| Atak | Opis | Ochrona |
|---|---|---|
| **przechwycenie sesji** (session hijacking) | kradzież identyfikatora (podsłuch, XSS) | HTTPS + `Secure`, `HttpOnly`, krótki czas życia |
| **XSS** | wstrzyknięty skrypt czyta dane strony | `HttpOnly`, kodowanie wyjścia, CSP |
| **CSRF** | obca strona wysyła żądanie z ciasteczkami ofiary | `SameSite`, tokeny anty-CSRF |
| **session fixation** | narzucenie ofierze znanego identyfikatora | nowy identyfikator po zalogowaniu |

## Na egzaminie

- HTTP jest bezstanowy — stan utrzymują ciasteczka, sesje lub tokeny.
- Sesja: dane na **serwerze**, w ciasteczku tylko **identyfikator**.
- Flagi: `HttpOnly` (brak dostępu JS), `Secure` (tylko HTTPS), `SameSite` (ochrona CSRF).
- localStorage — bezterminowo, sessionStorage — do zamknięcia karty, cookie — wysyłane do serwera.
- Ciasteczka inne niż niezbędne wymagają zgody użytkownika.

## Sprawdź się

1. Dlaczego do śledzenia zalogowanego użytkownika potrzebne są ciasteczka lub tokeny?
2. Co oznacza flaga `HttpOnly` i przed czym chroni?
3. Czym różni się `localStorage` od `sessionStorage`?
4. Gdzie są przechowywane dane sesji, a co trafia do przeglądarki?
5. Czy na zapamiętanie wybranego języka strony potrzebna jest zgoda użytkownika tak samo jak na ciasteczka reklamowe?

**Odpowiedzi:** 1. Bo HTTP jest bezstanowy — bez nich serwer nie wie, że kolejne żądania pochodzą od tego samego użytkownika. 2. Ciasteczko jest niedostępne dla JavaScriptu — chroni identyfikator sesji przed kradzieżą przez XSS. 3. `localStorage` przechowuje dane bezterminowo (między uruchomieniami przeglądarki), `sessionStorage` — tylko do zamknięcia karty. 4. Dane sesji są na serwerze; do przeglądarki trafia tylko identyfikator sesji w ciasteczku. 5. Nie zawsze w tym samym zakresie — reklamowe zawsze wymagają zgody; funkcjonalne (język) zwykle też, ale ciasteczka ściśle niezbędne do działania usługi (np. sesja logowania) nie wymagają zgody.
