**W skrócie:** podstawa programowa wymaga umiejętności tworzenia typowych elementów serwisów: **sklepu internetowego** (katalog produktów, wyszukiwarka i filtry, **koszyk**, zamówienie, płatność), **portalu** (artykuły, kategorie, komentarze, konta użytkowników, panel redakcji) i **serwisu rezerwacyjnego** (kalendarz dostępności, wybór terminu, blokada zajętych slotów, potwierdzenie). Wspólne dla wszystkich: model danych w bazie, API, logowanie z rolami, walidacja, bezpieczeństwo i ochrona danych osobowych (RODO).

## Sklep internetowy

### Funkcje

| Moduł | Funkcje |
|---|---|
| **Katalog** | lista produktów, kategorie, karta produktu (zdjęcia, opis, cena, dostępność), warianty (rozmiar, kolor) |
| **Wyszukiwanie** | po nazwie, filtry (cena od–do, kategoria, marka), sortowanie, **stronicowanie** |
| **Koszyk** | dodawanie, zmiana ilości, usuwanie, suma, kody rabatowe, zapamiętanie koszyka |
| **Zamówienie** | dane dostawy, wybór dostawy i płatności, podsumowanie, potwierdzenie e-mail |
| **Płatności** | bramka płatnicza (np. BLIK, karta, przelew online) — **dane kart obsługuje operator**, nie nasz serwer |
| **Konto klienta** | rejestracja, logowanie, historia zamówień, adresy |
| **Panel administratora** | produkty, stany magazynowe, zamówienia i ich statusy, klienci, raporty |
| **Prawo** | regulamin, polityka prywatności, prawo odstąpienia od umowy, zgody marketingowe |

### Model danych (uproszczony)

```text
Kategoria (Id, Nazwa, RodzicId)
Produkt (Id, Nazwa, Opis, Cena, StanMagazynowy, KategoriaId, Aktywny)
Uzytkownik (Id, Email, HasloHash, Rola)
Zamowienie (Id, UzytkownikId, Data, Status, Suma, AdresDostawy, SposobDostawy)
PozycjaZamowienia (Id, ZamowienieId, ProduktId, Ilosc, CenaJednostkowa)
```

**`CenaJednostkowa` w pozycji zamówienia** zapisuje cenę z chwili zakupu — zmiana ceny produktu później nie zmienia historycznych zamówień.

Statusy zamówienia: nowe → opłacone → w realizacji → wysłane → dostarczone (lub anulowane / zwrócone).

### Koszyk w React

```javascript
function useKoszyk() {
  const [koszyk, setKoszyk] = useState(() => {
    try { return JSON.parse(localStorage.getItem("koszyk")) ?? []; } catch { return []; }
  });

  useEffect(() => {
    localStorage.setItem("koszyk", JSON.stringify(koszyk));   // zapamiętanie między wizytami
  }, [koszyk]);

  const dodaj = (produkt) =>
    setKoszyk((k) => {
      const jest = k.find((p) => p.id === produkt.id);
      return jest
        ? k.map((p) => (p.id === produkt.id ? { ...p, ilosc: p.ilosc + 1 } : p))
        : [...k, { ...produkt, ilosc: 1 }];
    });

  const zmienIlosc = (id, ilosc) =>
    setKoszyk((k) => ilosc <= 0 ? k.filter((p) => p.id !== id)
                                : k.map((p) => (p.id === id ? { ...p, ilosc } : p)));

  const suma = koszyk.reduce((s, p) => s + p.cena * p.ilosc, 0);
  const liczba = koszyk.reduce((s, p) => s + p.ilosc, 0);
  return { koszyk, dodaj, zmienIlosc, suma, liczba };
}
```

**Bezpieczeństwo:** przy składaniu zamówienia klient wysyła tylko **identyfikatory i ilości**. Serwer sam pobiera **ceny z bazy**, sprawdza stany magazynowe, nalicza rabaty i sumę — cenie z przeglądarki nie wolno ufać. Zmniejszenie stanu magazynowego robi się w **transakcji**, by dwóch klientów nie kupiło ostatniej sztuki.

## Portal

| Moduł | Funkcje |
|---|---|
| **Treści** | artykuły z tytułem, zajawką, treścią, zdjęciem, autorem, datą publikacji, kategoriami i tagami |
| **Nawigacja** | menu kategorii, najnowsze, najpopularniejsze, archiwum, wyszukiwarka |
| **Użytkownicy** | rejestracja, profil, role: czytelnik, autor, redaktor, administrator |
| **Komentarze** | dodawanie, **moderacja**, zgłaszanie nadużyć, ochrona przed spamem |
| **Redakcja** | edytor treści, szkice, publikacja z datą, wersje |
| **SEO i udostępnianie** | przyjazne adresy (`/artykuly/nowy-telefon-recenzja`), metatagi, mapa strony, RSS |
| **Inne** | newsletter, powiadomienia, reklamy, statystyki |

Kluczowe kwestie:
- **treść od użytkowników (komentarze) koduje się przy wyświetlaniu** — ochrona przed XSS; edytor HTML z białą listą znaczników,
- **stronicowanie** list (`?strona=3`) zamiast wysyłania tysięcy artykułów naraz,
- pamięć podręczna (cache) dla popularnych stron,
- **przyjazny adres (slug)** generowany z tytułu: małe litery, myślniki, bez polskich znaków.

## Serwis rezerwacyjny

Przykłady: wizyty u lekarza lub fryzjera, sale, boiska, noclegi, bilety.

| Moduł | Funkcje |
|---|---|
| **Zasoby** | co rezerwujemy: pokój, stanowisko, specjalista, sala |
| **Dostępność** | godziny otwarcia, dni wolne, długość slotu, przerwy |
| **Kalendarz** | widok wolnych terminów, wybór daty i godziny |
| **Rezerwacja** | dane klienta, potwierdzenie, numer rezerwacji, e-mail/SMS |
| **Zarządzanie** | zmiana i **anulowanie** (z terminem), przypomnienia, lista oczekujących |
| **Płatność** | zaliczka, przedpłata, polityka zwrotów |
| **Panel** | grafik, blokowanie terminów, raport obłożenia |

### Najważniejszy problem: podwójna rezerwacja

Dwóch użytkowników jednocześnie wybiera ten sam wolny termin. Sprawdzenie „czy wolne” i zapis muszą być **atomowe**:
- ograniczenie **UNIQUE** w bazie (np. na parze zasób + początek slotu) — drugi zapis się nie powiedzie,
- lub **transakcja** z blokadą,
- lub tymczasowa **blokada terminu** na kilka minut podczas wypełniania formularza.

Sprawdzanie **nakładania się przedziałów czasu** (rezerwacje o różnej długości): dwa przedziały [A1, A2) i [B1, B2) nachodzą na siebie, gdy **A1 jest wcześniej niż B2 i B1 jest wcześniej niż A2**.

```sql
SELECT COUNT(*) FROM rezerwacje
WHERE zasob_id = @zasob
  AND poczatek < @nowyKoniec
  AND koniec > @nowyPoczatek;      -- > 0 oznacza kolizję
```

Strefy czasowe: przechowuj daty w **UTC**, wyświetlaj w czasie lokalnym użytkownika.

## Elementy wspólne każdego serwisu

| Obszar | Co zaplanować |
|---|---|
| **Architektura** | frontend (React/Angular) + API (ASP.NET Core / PHP / Node) + baza (MySQL / SQL Server) |
| **Użytkownicy** | rejestracja, logowanie, role, reset hasła |
| **Walidacja** | w formularzu (wygoda) i **na serwerze** (bezpieczeństwo) |
| **Bezpieczeństwo** | HTTPS, haszowanie haseł, zapytania parametryzowane, kodowanie wyjścia, CSRF, limity żądań |
| **RODO** | minimalizacja danych, zgody, polityka prywatności, prawo do usunięcia konta |
| **Dostępność i RWD** | działanie na telefonie, obsługa klawiaturą, kontrast, teksty alternatywne |
| **Wydajność** | stronicowanie, indeksy w bazie, cache, kompresja obrazów |
| **Powiadomienia** | e-mail (potwierdzenia, reset hasła), SMS |
| **Testy** | jednostkowe (logika koszyka, kolizje terminów), funkcjonalne (ścieżka zakupu), obciążeniowe |
| **Utrzymanie** | logi, kopie zapasowe bazy, monitorowanie błędów |

## Na egzaminie

- Sklep: katalog, filtry, **koszyk**, zamówienie, płatność, panel admina; ceny liczy **serwer**.
- Portal: artykuły, kategorie, komentarze z **moderacją**, role redakcyjne, stronicowanie.
- Rezerwacje: dostępne terminy, **zapobieganie podwójnej rezerwacji** (UNIQUE / transakcja).
- Wszędzie: logowanie z rolami, walidacja po obu stronach, HTTPS, RODO.

## Sprawdź się

1. Dlaczego w tabeli pozycji zamówienia zapisuje się cenę jednostkową, skoro cena jest w tabeli produktów?
2. Klient może zmienić w przeglądarce cenę produktu w koszyku na 1 zł. Jak temu zapobiec?
3. Jak zapobiec sytuacji, w której dwie osoby zarezerwują ten sam termin u fryzjera?
4. Podaj warunek nakładania się rezerwacji [10:00, 11:00) i [10:30, 11:30).
5. Wymień trzy role użytkowników typowe dla portalu informacyjnego.

**Odpowiedzi:** 1. Żeby zachować cenę z chwili zakupu — późniejsza zmiana ceny produktu nie może zmienić historycznych zamówień i faktur. 2. Serwer ignoruje cenę z przeglądarki: przyjmuje tylko identyfikatory i ilości, a ceny i sumę wylicza z bazy. 3. Atomowym zapisem: ograniczenie UNIQUE (zasób + termin) w bazie lub transakcja z blokadą, ewentualnie czasowa blokada terminu. 4. Nachodzą, bo 10:00 jest przed 11:30 i 10:30 jest przed 11:00 (A1 wcześniej niż B2 i B1 wcześniej niż A2). 5. Np. czytelnik, autor, redaktor (oraz administrator, moderator).
