**W skrócie:** aplikacja mobilna komunikuje się z serwerem przez **REST API**: wysyła żądania HTTP (**GET** — pobierz, **POST** — utwórz, **PUT/PATCH** — zmień, **DELETE** — usuń), a dane przesyła w formacie **JSON**. W .NET MAUI służy do tego **`HttpClient`** z metodami asynchronicznymi (`await`), a zamianę JSON ↔ obiekt C# wykonuje **`System.Text.Json`**. Trzeba obsłużyć **brak sieci**, **błędy serwera** (kody 4xx/5xx) i **opóźnienia** — interfejs nie może się zawiesić, a użytkownik powinien widzieć, że coś się ładuje.

## REST w pigułce

| Metoda | Adres | Działanie | Kod sukcesu |
|---|---|---|---|
| GET | `/api/zadania` | lista zadań | 200 OK |
| GET | `/api/zadania/7` | zadanie o id 7 | 200 / 404 |
| POST | `/api/zadania` | dodanie (JSON w treści) | 201 Created |
| PUT | `/api/zadania/7` | zastąpienie całego zadania | 200 / 204 |
| PATCH | `/api/zadania/7` | zmiana części pól | 200 / 204 |
| DELETE | `/api/zadania/7` | usunięcie | 204 No Content |

## JSON

```json
{
  "id": 7,
  "tytul": "Kupić mleko",
  "wykonane": false,
  "tagi": ["zakupy", "dom"],
  "termin": "2026-12-01T18:00:00"
}
```

Typy JSON: obiekt `{}`, tablica `[]`, napis, liczba, `true`/`false`, `null`. Klucze zawsze w cudzysłowach.

Klasa w C#, do której wczytamy dane:

```csharp
public class Zadanie
{
    public int Id { get; set; }
    public string Tytul { get; set; } = "";
    public bool Wykonane { get; set; }
    public List<string> Tagi { get; set; } = new();
    public DateTime? Termin { get; set; }
}
```

## HttpClient — pobieranie danych

```csharp
using System.Net.Http.Json;
using System.Text.Json;

public class ZadaniaApi
{
    private static readonly HttpClient http = new()          // jeden obiekt na całą aplikację
    {
        BaseAddress = new Uri("https://api.example.com/"),
        Timeout = TimeSpan.FromSeconds(15)
    };

    private static readonly JsonSerializerOptions opcje = new()
    {
        PropertyNameCaseInsensitive = true                    // "tytul" pasuje do Tytul
    };

    public async Task<List<Zadanie>> PobierzWszystkieAsync()
    {
        var odp = await http.GetAsync("api/zadania");
        odp.EnsureSuccessStatusCode();                        // wyjątek przy 4xx/5xx
        string json = await odp.Content.ReadAsStringAsync();
        return JsonSerializer.Deserialize<List<Zadanie>>(json, opcje) ?? new();
    }

    // krócej — rozszerzenia System.Net.Http.Json
    public Task<Zadanie?> PobierzAsync(int id)
        => http.GetFromJsonAsync<Zadanie>($"api/zadania/{id}", opcje);
}
```

**Nie twórz nowego `HttpClient` przy każdym żądaniu** — wyczerpuje to gniazda sieciowe. Jeden statyczny obiekt albo `IHttpClientFactory` z wstrzykiwaniem zależności.

## Wysyłanie danych

```csharp
public async Task<Zadanie?> DodajAsync(Zadanie z)
{
    var odp = await http.PostAsJsonAsync("api/zadania", z);   // serializacja + Content-Type: application/json
    if (!odp.IsSuccessStatusCode) return null;
    return await odp.Content.ReadFromJsonAsync<Zadanie>(opcje);
}

public async Task<bool> ZmienAsync(Zadanie z)
    => (await http.PutAsJsonAsync($"api/zadania/{z.Id}", z)).IsSuccessStatusCode;

public async Task<bool> UsunAsync(int id)
    => (await http.DeleteAsync($"api/zadania/{id}")).IsSuccessStatusCode;
```

Ręcznie (gdy potrzebne są dodatkowe nagłówki):

```csharp
var tresc = new StringContent(JsonSerializer.Serialize(z), System.Text.Encoding.UTF8, "application/json");
var zadanie = new HttpRequestMessage(HttpMethod.Post, "api/zadania") { Content = tresc };
zadanie.Headers.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
var odp = await http.SendAsync(zadanie);
```

## Użycie na stronie — z obsługą błędów

```csharp
public partial class ZadaniaPage : ContentPage
{
    private readonly ZadaniaApi api = new();
    public ObservableCollection<Zadanie> Zadania { get; } = new();

    public ZadaniaPage()
    {
        InitializeComponent();
        BindingContext = this;
    }

    protected override async void OnAppearing()
    {
        base.OnAppearing();
        await Zaladuj();
    }

    private async Task Zaladuj()
    {
        if (Connectivity.Current.NetworkAccess != NetworkAccess.Internet)
        {
            await DisplayAlert("Brak sieci", "Sprawdź połączenie z internetem.", "OK");
            return;
        }

        ladowanie.IsRunning = ladowanie.IsVisible = true;     // ActivityIndicator
        try
        {
            var lista = await api.PobierzWszystkieAsync();
            Zadania.Clear();
            foreach (var z in lista) Zadania.Add(z);
        }
        catch (HttpRequestException ex)
        {
            await DisplayAlert("Błąd", $"Serwer zwrócił błąd: {ex.StatusCode}", "OK");
        }
        catch (TaskCanceledException)
        {
            await DisplayAlert("Błąd", "Serwer nie odpowiada (przekroczony czas).", "OK");
        }
        catch (JsonException)
        {
            await DisplayAlert("Błąd", "Nieprawidłowe dane z serwera.", "OK");
        }
        finally
        {
            ladowanie.IsRunning = ladowanie.IsVisible = false;
        }
    }
}
```

## Asynchroniczność — dlaczego await

Żądanie sieciowe może trwać sekundy. Wywołanie **synchroniczne** zablokowałoby wątek interfejsu — aplikacja „zamarza”, a Android po kilku sekundach pokazuje komunikat **ANR** („Aplikacja nie odpowiada”). `async`/`await` zwalnia wątek interfejsu na czas oczekiwania.

- metody sieciowe zwracają `Task` / `Task<T>`, nazwy kończą się na `Async`,
- **nie** używaj `.Result` ani `.Wait()` — ryzyko zakleszczenia,
- `async void` tylko w procedurach zdarzeń.

## Lokalny serwer podczas testów

| Sytuacja | Adres |
|---|---|
| emulator Androida → API na tym samym komputerze | **`http://10.0.2.2:port`** (nie `localhost` — to sam emulator!) |
| symulator iOS → komputer | `http://localhost:port` |
| fizyczny telefon → komputer | adres IP komputera w sieci lokalnej, np. `http://192.168.1.20:5000` |

Android od wersji 9 domyślnie **blokuje HTTP bez szyfrowania** (cleartext). Na produkcji — tylko HTTPS; do testów lokalnych można dopuścić HTTP w konfiguracji zabezpieczeń sieci (`network_security_config.xml`) lub `android:usesCleartextTraffic="true"` w manifeście **wersji deweloperskiej**.

## Stan sieci

```csharp
bool online = Connectivity.Current.NetworkAccess == NetworkAccess.Internet;
var typy = Connectivity.Current.ConnectionProfiles;       // WiFi, Cellular...
Connectivity.Current.ConnectivityChanged += (s, e) =>
{
    // np. wznowienie synchronizacji po odzyskaniu sieci
};
```

Uprawnienie Androida: `ACCESS_NETWORK_STATE` (do sprawdzania stanu), `INTERNET` (do połączeń).

## Dobre praktyki

- **Tryb offline**: pokaż dane z lokalnej pamięci (SQLite, plik), zsynchronizuj po odzyskaniu sieci.
- Pokazuj **wskaźnik ładowania** i blokuj przycisk na czas wysyłki (brak podwójnego wysłania).
- Ustal rozsądny **Timeout**.
- Oszczędzaj transfer: stronicowanie (`?strona=2&ile=20`), kompresja, cache obrazów.
- Token w nagłówku `Authorization`, przechowywany w `SecureStorage`.
- Nie umieszczaj tajnych kluczy API w aplikacji — da się je wydobyć; pośredniczy własny serwer.

## Na egzaminie

- `HttpClient` + `GetAsync` / `PostAsJsonAsync` / `PutAsJsonAsync` / `DeleteAsync`, zawsze z `await`.
- JSON ↔ obiekt: `JsonSerializer.Serialize` / `Deserialize<T>`.
- Sprawdzanie wyniku: `IsSuccessStatusCode` lub `EnsureSuccessStatusCode()`.
- Obsługa błędów `try-catch` (`HttpRequestException`, `TaskCanceledException`).
- Emulator Androida → komputer: `10.0.2.2`.

## Sprawdź się

1. Którą metodą HTTP i na jaki adres wyślesz nowe zadanie do API `/api/zadania`?
2. Dlaczego żądania sieciowe wykonuje się asynchronicznie?
3. API działa na komputerze pod `http://localhost:5000`, ale aplikacja w emulatorze Androida nie może się połączyć. Co zmienić?
4. Jak zamienić tekst JSON na listę obiektów `Produkt`?
5. Dlaczego nie tworzy się nowego `HttpClient` przy każdym żądaniu?

**Odpowiedzi:** 1. POST na `/api/zadania` z danymi w JSON. 2. Żeby nie blokować wątku interfejsu — inaczej aplikacja zamarza (ANR na Androidzie). 3. Użyć adresu `http://10.0.2.2:5000` (i zezwolić na HTTP w wersji testowej lub użyć HTTPS). 4. `JsonSerializer.Deserialize<List<Produkt>>(json)`. 5. Każdy obiekt otwiera własne połączenia; masowe tworzenie wyczerpuje gniazda sieciowe — używa się jednego współdzielonego obiektu lub `IHttpClientFactory`.
