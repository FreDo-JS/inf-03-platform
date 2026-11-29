**W skrócie:** system logowania składa się z **rejestracji** (zapis użytkownika z **hasłem zahaszowanym** funkcją bcrypt/Argon2), **logowania** (porównanie podanego hasła ze skrótem, utworzenie sesji lub tokenu), **kontroli dostępu** do podstron i operacji (**autoryzacja**: role, uprawnienia, właściciel zasobu) oraz **wylogowania**. Kluczowa zasada: **każde chronione żądanie sprawdza serwer** — ukrycie przycisku czy przekierowanie w React to tylko wygoda, a nie zabezpieczenie.

## Elementy systemu

| Element | Zadanie |
|---|---|
| **Rejestracja** | walidacja danych, sprawdzenie unikalności loginu/e-maila, haszowanie hasła, zapis w bazie, często potwierdzenie e-maila |
| **Logowanie** | weryfikacja hasła, utworzenie sesji / wydanie tokenu, rejestracja zdarzenia |
| **Uwierzytelnianie** (authentication) | rozpoznanie użytkownika przy każdym żądaniu (ciasteczko sesji, token) |
| **Autoryzacja** (authorization) | decyzja, czy wolno wykonać operację (rola, właściciel) |
| **Wylogowanie** | unieważnienie sesji/tokenu, usunięcie ciasteczka |
| **Reset hasła** | jednorazowy, krótkotrwały link wysłany e-mailem |

## Przechowywanie haseł

```text
NIGDY:   haslo = "Kot123!"                       (jawny tekst)
NIGDY:   haslo = md5("Kot123!")                  (szybki skrót — łamany w sekundy)
NIGDY:   haslo = AES("Kot123!", klucz)           (szyfrowanie — da się odwrócić)
DOBRZE:  haslo = bcrypt("Kot123!", sól, koszt)   → $2b$12$Kx...  (wolny skrót z solą)
```

- **Funkcja skrótu** jest jednokierunkowa — z wyniku nie da się odzyskać hasła.
- **Sól** (losowa, inna dla każdego użytkownika, zapisana razem ze skrótem) sprawia, że takie same hasła mają różne skróty — nie działają gotowe tablice (*rainbow tables*).
- **Koszt** (liczba rund) celowo spowalnia obliczenia — utrudnia zgadywanie miliardów haseł.
- Algorytmy: **bcrypt**, **Argon2**, **PBKDF2**, scrypt.

```php
// PHP
$hash = password_hash($haslo, PASSWORD_DEFAULT);       // bcrypt z solą
if (password_verify($podane, $hashZBazy)) { /* OK */ }
```

```csharp
// C# (BCrypt.Net-Next); w ASP.NET Core Identity robi to PasswordHasher
string hash = BCrypt.Net.BCrypt.HashPassword(haslo);
bool ok = BCrypt.Net.BCrypt.Verify(podane, hash);
```

```javascript
// Node.js (bcrypt)
const hash = await bcrypt.hash(haslo, 12);
const ok = await bcrypt.compare(podane, hash);
```

## Przebieg logowania (serwer)

```csharp
[HttpPost("login")]
public async Task<IActionResult> Login(LoginDto dto)
{
    var u = await db.Uzytkownicy.SingleOrDefaultAsync(x => x.Email == dto.Email);

    // ten sam komunikat dla złego e-maila i złego hasła — nie zdradzamy, które konto istnieje
    if (u is null || !BCrypt.Net.BCrypt.Verify(dto.Haslo, u.HasloHash))
        return Unauthorized("Nieprawidłowy e-mail lub hasło");

    if (u.Zablokowany) return Forbid();

    string token = generator.Utworz(u.Id, u.Rola);      // JWT albo sesja/ciasteczko
    return Ok(new { token, u.Imie, u.Rola });
}
```

Dobre praktyki logowania:
- **jednakowy komunikat** dla nieznanego loginu i złego hasła,
- **ograniczenie prób** (blokada czasowa, rosnące opóźnienie, CAPTCHA po kilku błędach),
- tylko **HTTPS**,
- **MFA** (kod z aplikacji, SMS, klucz sprzętowy) dla kont wrażliwych,
- dziennik logowań (udane i nieudane, adres IP, czas) — bez zapisywania haseł,
- nowy identyfikator sesji po zalogowaniu.

## Kontrola dostępu do podstron i operacji

### Modele uprawnień

| Model | Opis | Przykład |
|---|---|---|
| **RBAC** (oparty na rolach) | użytkownik ma rolę, rola ma uprawnienia | uczeń, nauczyciel, administrator |
| oparty na uprawnieniach | konkretne prawa (`produkty.edytuj`) | panel sklepu |
| **właściciel zasobu** | dostęp tylko do własnych danych | „moje zamówienia” |
| ABAC (atrybuty) | reguły z atrybutów (dział, godzina, lokalizacja) | systemy firmowe |

### Po stronie serwera — obowiązkowo

```csharp
[Authorize]                                       // tylko zalogowani
[HttpGet("zamowienia/{id}")]
public async Task<IActionResult> Zamowienie(int id)
{
    int mojeId = int.Parse(User.FindFirst(ClaimTypes.NameIdentifier)!.Value);
    var z = await db.Zamowienia.FindAsync(id);
    if (z is null) return NotFound();
    if (z.UzytkownikId != mojeId && !User.IsInRole("Admin"))
        return Forbid();                          // cudze zamówienie → 403
    return Ok(z);
}

[Authorize(Roles = "Admin")]                      // tylko administrator
[HttpDelete("uzytkownicy/{id}")]
public async Task<IActionResult> UsunUzytkownika(int id) { /* ... */ }
```

```php
// PHP — na początku chronionej podstrony
session_start();
if (!isset($_SESSION['uzytkownik_id'])) {
    header('Location: logowanie.php');
    exit;                                        // bez exit kod strony wykona się dalej!
}
if ($_SESSION['rola'] !== 'admin') {
    http_response_code(403);
    exit('Brak uprawnień');
}
```

Typowa luka: **IDOR** — serwer sprawdza tylko, czy użytkownik jest zalogowany, a nie czy zasób (`/faktury/106`) należy do niego.

### Po stronie klienta — tylko wygoda

```javascript
// React: ukrycie trasy dla niezalogowanych
function Chroniona({ children, rola }) {
  const { uzytkownik } = useAuth();
  if (!uzytkownik) return <Navigate to="/logowanie" replace />;
  if (rola && uzytkownik.rola !== rola) return <p>Brak dostępu</p>;
  return children;
}

// ukrycie przycisku
{uzytkownik?.rola === "admin" && <button onClick={usun}>Usuń</button>}
```

Kod frontendu każdy może podejrzeć i zmienić w przeglądarce, a żądania wysłać ręcznie (Postman, `curl`). Dlatego **dane i operacje** musi chronić API.

## Formularz logowania w React

```javascript
function Logowanie() {
  const [email, setEmail] = useState("");
  const [haslo, setHaslo] = useState("");
  const [blad, setBlad] = useState("");
  const [wysylanie, setWysylanie] = useState(false);
  const navigate = useNavigate();

  const zaloguj = async (e) => {
    e.preventDefault();
    setBlad("");
    setWysylanie(true);
    try {
      const odp = await fetch("/api/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        credentials: "include",                    // wysyłanie/odbiór ciasteczek
        body: JSON.stringify({ email, haslo }),
      });
      if (odp.status === 401) { setBlad("Nieprawidłowy e-mail lub hasło"); return; }
      if (!odp.ok) { setBlad("Błąd serwera, spróbuj później"); return; }
      navigate("/panel");
    } finally {
      setWysylanie(false);
    }
  };

  return (
    <form onSubmit={zaloguj}>
      <input type="email" value={email} onChange={(e) => setEmail(e.target.value)}
             autoComplete="username" required />
      <input type="password" value={haslo} onChange={(e) => setHaslo(e.target.value)}
             autoComplete="current-password" required />
      {blad && <p className="blad">{blad}</p>}
      <button disabled={wysylanie}>{wysylanie ? "Logowanie..." : "Zaloguj"}</button>
    </form>
  );
}
```

`type="password"` ukrywa znaki, `autoComplete` pomaga menedżerom haseł.

## Wymagania wobec haseł (zalecenia współczesne)

- **długość ważniejsza niż złożoność** — min. 8, lepiej 12+ znaków, dopuszczalne długie frazy,
- sprawdzanie haseł z **wycieków** i słowników (np. „123456”, „haslo1”),
- brak wymuszania okresowej zmiany bez powodu,
- wskaźnik siły hasła w formularzu,
- zgoda na wklejanie (menedżery haseł).

## Logowanie przez zewnętrznego dostawcę

**OAuth 2.0 / OpenID Connect** — „Zaloguj przez Google / Microsoft / GitHub”. Aplikacja nie dostaje hasła, tylko potwierdzenie tożsamości od dostawcy. Mniej haseł do przechowywania, MFA po stronie dostawcy.

## Na egzaminie

- Hasła: **bcrypt/Argon2 z solą** (`password_hash` / `password_verify` w PHP), nigdy jawnie ani MD5.
- Uwierzytelnianie (kim jesteś, 401) a autoryzacja (co ci wolno, 403).
- Kontrola dostępu **na serwerze** przy każdym żądaniu; sprawdzanie właściciela zasobu.
- Ten sam komunikat dla złego loginu i hasła; limit prób; HTTPS.
- W PHP po `header('Location: ...')` zawsze `exit`.

## Sprawdź się

1. Dlaczego hasła haszuje się bcryptem, a nie MD5?
2. Do czego służy sól przy haszowaniu haseł?
3. Formularz logowania zwraca „Nie ma takiego użytkownika” albo „Złe hasło”. Co jest nie tak?
4. W aplikacji React przycisk „Usuń użytkownika” jest widoczny tylko dla admina. Czy to wystarczające zabezpieczenie?
5. Co się stanie w PHP, jeśli po `header('Location: login.php');` zabraknie `exit`?

**Odpowiedzi:** 1. MD5 jest bardzo szybki (łatwo sprawdzić miliardy haseł) i bez soli; bcrypt jest celowo wolny, ma regulowany koszt i sól. 2. Sprawia, że takie same hasła mają różne skróty — chroni przed tablicami tęczowymi i jednoczesnym łamaniem wielu kont. 3. Zdradza, które konta istnieją (enumeracja użytkowników) — powinien być jeden wspólny komunikat. 4. Nie — serwer musi sprawdzić rolę przy żądaniu usunięcia, bo żądanie można wysłać z pominięciem interfejsu. 5. Skrypt wykona się dalej i może wysłać chronioną treść, mimo nagłówka przekierowania.
