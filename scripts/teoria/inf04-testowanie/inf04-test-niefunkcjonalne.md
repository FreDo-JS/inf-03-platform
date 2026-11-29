**W skrócie:** testy **funkcjonalne** sprawdzają, *co* system robi; **niefunkcjonalne** — *jak dobrze* to robi. Najważniejsze rodzaje: **wydajnościowe** (czas odpowiedzi przy typowym ruchu), **obciążeniowe** (zachowanie przy spodziewanym maksymalnym obciążeniu), **przeciążeniowe / stresowe** (powyżej limitów — gdzie i jak system się psuje), **użyteczności** (czy użytkownik sprawnie osiąga cel), **bezpieczeństwa** (podatności, uprawnienia), a także **dostępności**, **kompatybilności** i **niezawodności**. Każdy taki test wymaga **mierzalnego kryterium**, np. „95% żądań poniżej 500 ms przy 200 użytkownikach”.

## Przegląd

| Rodzaj | Pytanie | Przykładowe kryterium | Narzędzia |
|---|---|---|---|
| **wydajnościowe** | jak szybko działa przy normalnym ruchu? | strona ładuje się w mniej niż 2 s | Lighthouse, DevTools, JMeter |
| **obciążeniowe (load)** | czy wytrzyma spodziewany szczyt? | 500 jednoczesnych użytkowników, błędy poniżej 1% | JMeter, k6, Gatling, Locust |
| **przeciążeniowe (stress)** | co się stanie powyżej limitu, czy wróci do normy? | system nie traci danych, zwraca 503 zamiast się zawieszać | JMeter, k6 |
| **wytrzymałościowe (soak)** | czy działa stabilnie przez wiele godzin? | brak wycieków pamięci po 12 h | k6, monitoring |
| **skokowe (spike)** | nagły wzrost ruchu (np. start promocji) | | k6 |
| **skalowalności** | czy dodanie serwerów zwiększa przepustowość? | | |
| **użyteczności** | czy użytkownicy łatwo osiągają cel? | 9 na 10 osób kończy zakup bez pomocy w czasie poniżej 3 min | testy z użytkownikami, nagrania, ankiety SUS |
| **bezpieczeństwa** | czy da się obejść zabezpieczenia? | brak podatności z OWASP Top 10 | OWASP ZAP, Burp Suite, skanery zależności |
| **dostępności** | czy korzystają osoby z niepełnosprawnościami? | zgodność z WCAG 2.1 AA | Lighthouse, axe, WAVE, czytnik ekranu |
| **kompatybilności** | czy działa w różnych przeglądarkach/urządzeniach? | Chrome, Firefox, Edge, Safari; Android 10+, iOS 15+ | BrowserStack, emulatory |
| **niezawodności / odtwarzania** | czy przetrwa awarię i odtworzy dane? | odtworzenie z kopii w mniej niż 1 h | testy odtwarzania kopii |
| **instalacyjne** | czy instalacja/aktualizacja/deinstalacja działa? | | |

## Testy wydajnościowe i obciążeniowe

### Metryki

| Metryka | Znaczenie |
|---|---|
| **czas odpowiedzi** | od wysłania żądania do otrzymania odpowiedzi; podaje się percentyle **p50, p95, p99** (średnia ukrywa skrajne przypadki) |
| **przepustowość** | liczba żądań/transakcji na sekundę (RPS, TPS) |
| **współczynnik błędów** | % żądań zakończonych błędem (5xx, timeout) |
| **liczba jednoczesnych użytkowników** | |
| **zużycie zasobów** | CPU, pamięć, dysk, sieć, połączenia z bazą |

**p95 = 800 ms** oznacza, że 95% żądań obsłużono w czasie do 800 ms, a 5% trwało dłużej.

### Przebieg

1. Ustal **cel i kryteria** (wymagania niefunkcjonalne).
2. Przygotuj **środowisko** możliwie podobne do produkcyjnego i realistyczne dane.
3. Zaprojektuj **scenariusze** odzwierciedlające zachowanie użytkowników (przeglądanie, wyszukiwanie, zakup w proporcjach).
4. Zwiększaj obciążenie **stopniowo** (rampa), obserwuj metryki.
5. Znajdź **wąskie gardło** (baza, CPU, brak indeksu, zapytania N+1, brak cache).
6. Popraw i **powtórz** test.

```javascript
// k6 — prosty test obciążeniowy
import http from "k6/http";
import { check, sleep } from "k6";

export const options = {
  stages: [
    { duration: "1m", target: 100 },   // rampa do 100 wirtualnych użytkowników
    { duration: "3m", target: 100 },   // utrzymanie
    { duration: "1m", target: 0 },
  ],
  thresholds: { http_req_duration: ["p(95)<500"], http_req_failed: ["rate<0.01"] },
};

export default function () {
  const r = http.get("https://test.example.com/api/produkty");
  check(r, { "status 200": (res) => res.status === 200 });
  sleep(1);
}
```

### Wydajność frontendu

**Lighthouse** (DevTools → Lighthouse) ocenia stronę w kategoriach: Wydajność, Dostępność, Sprawdzone metody, SEO. Kluczowe wskaźniki (**Core Web Vitals**): **LCP** (wczytanie największego elementu), **INP** (reakcja na interakcję), **CLS** (przesunięcia układu). Zakładka **Sieć** pokazuje czas i rozmiar każdego zasobu, **Wydajność** — nagranie działania strony.

## Testy użyteczności

- **Testy z użytkownikami**: 5–8 osób z grupy docelowej wykonuje zadania („Zarezerwuj wizytę na piątek”), moderator obserwuje, nie podpowiada; użytkownik myśli na głos.
- **Metryki**: odsetek ukończonych zadań, czas wykonania, liczba błędów, subiektywna ocena (kwestionariusz **SUS**).
- **Ocena heurystyczna**: ekspert sprawdza interfejs według heurystyk Nielsena (widoczność stanu, spójność, zapobieganie błędom…).
- **Testy A/B**: dwie wersje interfejsu dla różnych grup, porównanie wyników (np. konwersji).
- Narzędzia: nagrania sesji, mapy cieplne kliknięć, ankiety.

Już **5 użytkowników** wykrywa większość istotnych problemów użyteczności.

## Testy bezpieczeństwa

| Rodzaj | Opis |
|---|---|
| **skanowanie podatności** | automatyczne narzędzia (OWASP ZAP, Nessus) |
| **analiza statyczna kodu** (SAST) | szukanie niebezpiecznych konstrukcji w kodzie (SonarQube, CodeQL) |
| **analiza dynamiczna** (DAST) | atakowanie działającej aplikacji |
| **skanowanie zależności** | znane luki w bibliotekach (`npm audit`, `dotnet list package --vulnerable`, Dependabot) |
| **testy penetracyjne** | etyczny haker próbuje włamać się do systemu — **tylko za pisemną zgodą właściciela** |
| **przegląd konfiguracji** | nagłówki bezpieczeństwa, HTTPS, uprawnienia, domyślne hasła |

Typowe przypadki: SQL injection w polach formularzy, XSS w komentarzach, dostęp do cudzych danych przez zmianę id w adresie (IDOR), brak limitu prób logowania, ujawnianie szczegółów błędów, przesyłanie haseł bez HTTPS.

## Testy dostępności

- obsługa wyłącznie **klawiaturą** (Tab, Enter, Esc, widoczny fokus),
- **czytnik ekranu** (NVDA, VoiceOver, TalkBack) — etykiety pól, teksty alternatywne obrazów, nagłówki,
- **kontrast** (min. 4,5 : 1 dla zwykłego tekstu),
- powiększenie do 200% bez utraty treści,
- informacja nie tylko kolorem.

## Na egzaminie

- Niefunkcjonalne = **jak** działa: wydajność, obciążenie, użyteczność, bezpieczeństwo, dostępność, kompatybilność.
- Obciążeniowe — przy spodziewanym maksimum; przeciążeniowe — **powyżej** limitu.
- Metryki: czas odpowiedzi (p95), przepustowość, błędy, zużycie zasobów.
- Narzędzia: JMeter/k6 (obciążenie), Lighthouse (wydajność strony, dostępność), OWASP ZAP (bezpieczeństwo).
- Kryterium musi być mierzalne.

## Sprawdź się

1. Czym różni się test obciążeniowy od przeciążeniowego?
2. Podaj mierzalne kryterium dla testu wydajnościowego wyszukiwarki produktów.
3. Ilu użytkowników zwykle wystarcza, by wykryć większość problemów w teście użyteczności?
4. Wymień trzy przypadki, które sprawdzisz w teście bezpieczeństwa formularza logowania.
5. Dlaczego w testach wydajności podaje się percentyl p95, a nie tylko średni czas odpowiedzi?

**Odpowiedzi:** 1. Obciążeniowy sprawdza działanie przy spodziewanym maksymalnym ruchu, przeciążeniowy — powyżej limitu, by zobaczyć, kiedy i jak system zawodzi oraz czy wraca do normy. 2. Np. „95% wyszukiwań zwraca wynik w czasie poniżej 500 ms przy 200 jednoczesnych użytkownikach, a odsetek błędów jest mniejszy niż 1%”. 3. Ok. 5 osób. 4. Np. SQL injection w polu loginu, brak limitu prób (zgadywanie haseł), transmisja bez HTTPS, komunikat zdradzający istnienie konta. 5. Średnia ukrywa wolne odpowiedzi; p95 pokazuje, ile czekają użytkownicy w najgorszych typowych przypadkach.
