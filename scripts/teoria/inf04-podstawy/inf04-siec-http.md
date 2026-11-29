**W skrócie:** aplikacja, która pobiera dane z internetu, korzysta z warstwowego modelu **TCP/IP**: adres **IP** wskazuje komputer, **port** wskazuje program na tym komputerze, **TCP** dba o niezawodne dostarczenie danych, a **HTTP** określa, jak wygląda zapytanie i odpowiedź. Typowa wymiana: klient wysyła żądanie `GET /api/produkty`, serwer odpowiada kodem **200** i treścią w **JSON**. Programista musi rozumieć metody, kody statusu, nagłówki i to, skąd się biorą błędy typu 404, 500 czy CORS.

## Model TCP/IP

| Warstwa | Zadanie | Przykładowe protokoły |
|---|---|---|
| Aplikacji | dane konkretnych usług | HTTP/HTTPS, DNS, FTP, SMTP, SSH, WebSocket |
| Transportowa | połączenie między programami (porty), niezawodność | **TCP**, **UDP** |
| Internetowa | adresowanie i trasowanie pakietów | **IP** (IPv4, IPv6), ICMP (ping) |
| Dostępu do sieci | przesył w sieci lokalnej | Ethernet, Wi-Fi |

Model **OSI** ma 7 warstw (fizyczna, łącza danych, sieciowa, transportowa, sesji, prezentacji, aplikacji) — TCP/IP łączy górne trzy w jedną warstwę aplikacji.

## Adres IP, port, DNS

- **Adres IPv4**: cztery liczby 0–255, np. `192.168.1.10`. **IPv6**: 128 bitów zapisanych szesnastkowo, np. `2001:db8::1`.
- `127.0.0.1` / `localhost` — **pętla zwrotna**, własny komputer. Serwer deweloperski działa właśnie tam.
- Adresy prywatne (sieci lokalne): `10.x.x.x`, `172.16–31.x.x`, `192.168.x.x`.
- **Port** (0–65535) identyfikuje usługę. Para *adres IP + port* to **gniazdo (socket)**.
- **DNS** zamienia nazwę domeny (`example.com`) na adres IP.

| Port | Usługa |
|---|---|
| 80 | HTTP |
| 443 | HTTPS |
| 21 | FTP |
| 22 | SSH |
| 25 | SMTP |
| 53 | DNS |
| 3306 | MySQL |
| 3000 | serwer deweloperski Reacta (npm start) |
| 4200 | serwer deweloperski Angulara (ng serve) |
| 5000/5001, 7xxx | ASP.NET Core (Kestrel), zależnie od szablonu |

## TCP a UDP

| | TCP | UDP |
|---|---|---|
| Połączenie | nawiązywane (**three-way handshake**: SYN, SYN-ACK, ACK) | bezpołączeniowy |
| Niezawodność | potwierdzenia, retransmisja, kolejność pakietów | brak gwarancji |
| Szybkość | wolniejszy | szybszy, mniejszy narzut |
| Zastosowania | WWW, poczta, przesyłanie plików, API | gry online, VoIP, strumienie wideo, DNS |

## HTTP — zapytanie i odpowiedź

HTTP jest **bezstanowy**: każde żądanie jest niezależne, serwer sam z siebie nie pamięta poprzednich (stan utrzymuje się ciasteczkami, sesjami, tokenami).

Przykładowe żądanie:

```http
POST /api/zamowienia HTTP/1.1
Host: sklep.example.com
Content-Type: application/json
Authorization: Bearer eyJhbGciOi...

{"produktId": 12, "ilosc": 2}
```

Przykładowa odpowiedź:

```http
HTTP/1.1 201 Created
Content-Type: application/json; charset=utf-8
Location: /api/zamowienia/501

{"id": 501, "status": "nowe"}
```

### Metody

| Metoda | Znaczenie | Typowe użycie w REST |
|---|---|---|
| **GET** | pobierz zasób | lista produktów, szczegóły |
| **POST** | utwórz nowy zasób / wyślij dane | dodanie zamówienia, logowanie |
| **PUT** | zastąp cały zasób | aktualizacja całego rekordu |
| **PATCH** | zmień część zasobu | zmiana statusu |
| **DELETE** | usuń zasób | usunięcie rekordu |

GET nie powinien zmieniać danych na serwerze; parametry GET trafiają do adresu (`?kategoria=3`), więc nie przesyła się nimi haseł.

### Kody odpowiedzi

| Grupa | Znaczenie | Najważniejsze |
|---|---|---|
| 1xx | informacyjne | 101 Switching Protocols (WebSocket) |
| **2xx** | sukces | **200 OK**, **201 Created**, 204 No Content |
| **3xx** | przekierowania | 301 Moved Permanently, 302 Found, 304 Not Modified |
| **4xx** | błąd klienta | **400 Bad Request**, **401 Unauthorized** (brak logowania), **403 Forbidden** (brak uprawnień), **404 Not Found**, 405 Method Not Allowed, 409 Conflict, 429 Too Many Requests |
| **5xx** | błąd serwera | **500 Internal Server Error**, 502 Bad Gateway, 503 Service Unavailable |

### Ważne nagłówki

| Nagłówek | Rola |
|---|---|
| `Content-Type` | typ treści: `application/json`, `text/html`, `multipart/form-data` |
| `Accept` | jakiej odpowiedzi oczekuje klient |
| `Authorization` | dane uwierzytelniające, np. token `Bearer` |
| `Cookie` / `Set-Cookie` | ciasteczka (sesja) |
| `Cache-Control` | zasady przechowywania w pamięci podręcznej |
| `Access-Control-Allow-Origin` | **CORS** — z jakich domen przeglądarka pozwoli czytać odpowiedź |

## HTTPS

HTTPS = HTTP przez **TLS**. Szyfruje transmisję, zapewnia integralność i potwierdza tożsamość serwera **certyfikatem** wystawionym przez urząd certyfikacji. Port 443. Hasła, tokeny i dane osobowe przesyła się wyłącznie przez HTTPS.

## Jak aplikacja wysyła żądanie

```csharp
// C# — HttpClient (aplikacja konsolowa, desktopowa, .NET MAUI)
using var http = new HttpClient();
var odp = await http.GetAsync("https://api.example.com/produkty");
odp.EnsureSuccessStatusCode();          // wyjątek przy 4xx/5xx
string json = await odp.Content.ReadAsStringAsync();
```

```javascript
// JavaScript — fetch (React)
const odp = await fetch("/api/produkty");
if (!odp.ok) throw new Error("Błąd " + odp.status);   // fetch NIE rzuca przy 404/500
const dane = await odp.json();
```

## Typowe problemy

- **CORS** — frontend na `localhost:3000` pyta API na `localhost:5000`: to inne pochodzenie (inny port), więc serwer musi zezwolić nagłówkiem `Access-Control-Allow-Origin`.
- **Mixed content** — strona HTTPS pobiera zasób przez HTTP; przeglądarka blokuje.
- **Timeout** — serwer nie odpowiada; aplikacja powinna pokazać komunikat, a nie zawiesić się.
- **Brak sieci** w aplikacji mobilnej — trzeba obsłużyć wyjątek i ewentualnie uprawnienie `INTERNET` w Androidzie.

Narzędzia diagnostyczne: `ping`, `tracert`/`traceroute`, `nslookup`, `ipconfig`/`ip a`, zakładka **Sieć (Network)** w narzędziach deweloperskich przeglądarki, Postman.

## Na egzaminie

- IP wskazuje komputer, **port** — usługę; HTTP 80, HTTPS 443.
- TCP jest niezawodny i połączeniowy, UDP szybki i bezpołączeniowy.
- GET pobiera, POST tworzy, PUT/PATCH zmienia, DELETE usuwa.
- 2xx sukces, 4xx błąd klienta (404, 401, 403), 5xx błąd serwera (500).
- HTTP jest bezstanowy.

## Sprawdź się

1. Czym różni się kod 401 od 403?
2. Którą metodą HTTP wyślesz dane formularza rejestracji?
3. Dlaczego do transmisji rozmowy głosowej częściej używa się UDP niż TCP?
4. Co oznacza adres `127.0.0.1`?
5. Aplikacja React na porcie 3000 nie może odczytać odpowiedzi z API na porcie 5000, choć API działa. Jaka jest prawdopodobna przyczyna?

**Odpowiedzi:** 1. 401 — użytkownik nie jest uwierzytelniony (brak/nieprawidłowe logowanie); 403 — jest zalogowany, ale nie ma uprawnień. 2. POST. 3. Bo liczy się niskie opóźnienie, a pojedynczy zgubiony pakiet jest mniej szkodliwy niż czekanie na retransmisję. 4. Pętlę zwrotną — własny komputer (localhost). 5. Brak zgody CORS — serwer nie zwraca nagłówka `Access-Control-Allow-Origin` dla `http://localhost:3000`.
