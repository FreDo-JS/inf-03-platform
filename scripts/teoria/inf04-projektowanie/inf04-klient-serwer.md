**W skrócie:** w architekturze **klient–serwer** **klient** (przeglądarka, aplikacja mobilna, program okienkowy) wysyła **żądania**, a **serwer** je przetwarza i zwraca **odpowiedzi**. Serwer przechowuje dane i logikę wspólną dla wszystkich użytkowników, klient odpowiada za interfejs. Typowa aplikacja ma **trzy warstwy**: **prezentacji** (frontend), **logiki biznesowej** (backend, API) i **danych** (baza danych). Kluczowa zasada: **klientowi nie wolno ufać** — każdą walidację i każdą decyzję o uprawnieniach serwer musi powtórzyć u siebie.

## Role

| | Klient | Serwer |
|---|---|---|
| Inicjuje komunikację | **tak** — wysyła żądanie | nie — czeka na żądania (nasłuchuje na porcie) |
| Liczba | wielu | jeden lub kilka (klaster) |
| Zadania | interfejs, wstępna walidacja, wyświetlanie danych | logika biznesowa, dostęp do bazy, autoryzacja, obliczenia |
| Przykłady | przeglądarka, aplikacja React, aplikacja MAUI, klient poczty | serwer WWW (Apache, nginx, IIS, Kestrel), serwer bazy danych, serwer pocztowy |

## Architektury warstwowe

### Dwuwarstwowa (2-tier)

Klient łączy się **bezpośrednio z bazą danych** (np. aplikacja okienkowa z wpisanym łańcuchem połączenia do serwera SQL).
- prosta, szybka do zrobienia,
- **niebezpieczna** — dane logowania do bazy są w aplikacji klienta, każdy użytkownik może je wydobyć,
- trudna w aktualizacji — zmiana logiki wymaga nowej wersji programu u wszystkich.

### Trójwarstwowa (3-tier) — standard

```text
[ Warstwa prezentacji ]  →  [ Warstwa logiki (API) ]  →  [ Warstwa danych ]
 React / MAUI / WPF         ASP.NET Core / PHP / Node     MySQL / SQL Server / PostgreSQL
        HTTP + JSON                  SQL
```

- klient **nie zna** bazy danych, rozmawia tylko z API,
- logika i uprawnienia w jednym miejscu (serwer),
- łatwo dodać nowego klienta (aplikację mobilną obok webowej) — korzysta z tego samego API,
- każda warstwa może być skalowana osobno.

### Wielowarstwowa i mikroserwisy

Duże systemy dzielą backend na wiele niezależnych usług (mikroserwisów): osobno konta użytkowników, płatności, katalog produktów, powiadomienia. Każda ma swoją bazę i API. Przeciwieństwo to **monolit** — jedna aplikacja zawierająca wszystko.

## Podział odpowiedzialności

| Zadanie | Gdzie | Dlaczego |
|---|---|---|
| wygląd, układ, animacje | klient | dotyczy tylko prezentacji |
| walidacja „dla wygody” (puste pole, format e-maila) | klient **i** serwer | szybka informacja dla użytkownika, ale klienta można obejść |
| **walidacja ostateczna** | **serwer** | żądanie można wysłać z pominięciem interfejsu (Postman, curl) |
| obliczenie ceny, rabatu, sumy zamówienia | **serwer** | inaczej klient mógłby wysłać własną cenę |
| sprawdzenie uprawnień | **serwer** | ukrycie przycisku w interfejsie niczego nie chroni |
| dostęp do bazy danych | **serwer** | dane logowania do bazy nie mogą trafić do klienta |
| sekrety (klucze API, hasła) | **serwer** | wszystko, co jest w kodzie klienta, jest publiczne |

## Komunikacja

| Sposób | Opis | Zastosowanie |
|---|---|---|
| **REST** (HTTP + JSON) | zasoby pod adresami, metody GET/POST/PUT/DELETE | najczęstszy wybór dla API |
| **GraphQL** | klient sam określa w zapytaniu, jakie pola chce dostać | złożone frontendy |
| **WebSocket** | stałe, dwukierunkowe połączenie | czat, powiadomienia na żywo, gry |
| **gRPC** | szybkie binarne wywołania zdalne | komunikacja między mikroserwisami |

Przykładowe API REST dla sklepu:

| Metoda i adres | Działanie |
|---|---|
| `GET /api/produkty` | lista produktów |
| `GET /api/produkty/5` | produkt o id 5 |
| `POST /api/produkty` | dodanie produktu (dane w treści żądania) |
| `PUT /api/produkty/5` | aktualizacja produktu 5 |
| `DELETE /api/produkty/5` | usunięcie produktu 5 |

## Bezstanowość i sesje

HTTP jest bezstanowy, więc serwer rozpoznaje klienta przez:
- **sesję** — identyfikator w ciasteczku, dane po stronie serwera,
- **token** (np. JWT) — przesyłany w nagłówku `Authorization: Bearer …`.

Serwer bezstanowy łatwiej **skalować**: każde żądanie może obsłużyć inny egzemplarz serwera za **load balancerem**.

## Architektura peer-to-peer (P2P) — dla porównania

Każdy węzeł jest jednocześnie klientem i serwerem (BitTorrent, część komunikatorów, blockchain). Brak centralnego punktu awarii, ale trudniejsza kontrola nad danymi i bezpieczeństwem.

| | Klient–serwer | P2P |
|---|---|---|
| Zarządzanie | centralne | rozproszone |
| Punkt awarii | serwer | brak jednego |
| Bezpieczeństwo i kontrola | łatwiejsze | trudniejsze |
| Skalowanie | trzeba rozbudować serwer | rośnie z liczbą uczestników |

## Zalety i wady klient–serwer

| Zalety | Wady |
|---|---|
| centralne dane i kopie zapasowe | serwer to pojedynczy punkt awarii |
| łatwe aktualizacje logiki (tylko serwer) | obciążenie serwera przy wielu klientach |
| kontrola dostępu w jednym miejscu | koszt utrzymania infrastruktury |
| wielu różnych klientów korzysta z jednego API | wymaga połączenia z siecią |

## Na egzaminie

- Klient wysyła żądanie, serwer odpowiada; klient inicjuje komunikację.
- Trzy warstwy: prezentacji, logiki, danych.
- Walidacja i uprawnienia — **zawsze na serwerze**, w kliencie tylko dodatkowo.
- REST: zasoby + metody HTTP, dane w JSON.

## Sprawdź się

1. Dlaczego aplikacja mobilna nie powinna łączyć się bezpośrednio z bazą danych MySQL?
2. W formularzu zamówienia pole „cena” jest ukryte, a jego wartość wysyłana do serwera. Co jest nie tak?
3. Wymień trzy warstwy typowej aplikacji i przykładową technologię dla każdej.
4. Którą metodą i pod jaki adres wyślesz żądanie usunięcia użytkownika o id 12 w API REST?
5. Czym różni się architektura P2P od klient–serwer?

**Odpowiedzi:** 1. Musiałaby zawierać dane logowania do bazy (każdy mógłby je wydobyć), a logika i uprawnienia byłyby po stronie klienta — można je obejść. 2. Klient może zmienić cenę; serwer musi sam pobrać cenę z bazy i wyliczyć kwotę. 3. Prezentacji (React/MAUI), logiki (ASP.NET Core Web API), danych (MySQL/SQL Server). 4. `DELETE /api/uzytkownicy/12`. 5. W P2P każdy węzeł jest jednocześnie klientem i serwerem, nie ma centralnego serwera.
