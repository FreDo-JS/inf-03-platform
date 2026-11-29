**W skrócie:** aplikacja mobilna przechowuje dane lokalnie na kilka sposobów, zależnie od rodzaju danych: **Preferences** — małe ustawienia klucz–wartość (motyw, ostatni login, wynik rekordu); **SecureStorage** — sekrety (tokeny, hasła) w szyfrowanym magazynie systemu (Keystore na Androidzie, Keychain na iOS); **pliki** w katalogu aplikacji (JSON, tekst, zdjęcia); **baza danych SQLite** — większe, uporządkowane zbiory rekordów. Dane w katalogu aplikacji są prywatne dla niej i znikają po odinstalowaniu.

## Którą metodę wybrać

| Rodzaj danych | Mechanizm | Przykład |
|---|---|---|
| proste ustawienia (bool, liczba, tekst) | **`Preferences`** | ciemny motyw, język, rekord w grze, „nie pokazuj ponownie” |
| dane wrażliwe | **`SecureStorage`** | token logowania, klucz API, PIN |
| dokument, lista obiektów, zdjęcie | **plik** (`FileSystem.AppDataDirectory`) | notatki w JSON, cache obrazów |
| wiele rekordów, wyszukiwanie, sortowanie | **SQLite** | lista zakupów, dziennik treningów, kontakty |
| dane współdzielone między urządzeniami | **serwer / chmura** (REST API) | konto użytkownika, synchronizacja |
| dane tymczasowe | `FileSystem.CacheDirectory` | pobrane miniatury (system może je usunąć) |

## Preferences

```csharp
// zapis
Preferences.Default.Set("ciemny_motyw", true);
Preferences.Default.Set("rekord", 1250);
Preferences.Default.Set("ostatni_login", "ola123");
Preferences.Default.Set("ostatnia_wizyta", DateTime.Now);

// odczyt z wartością domyślną (gdy klucza nie ma)
bool ciemny = Preferences.Default.Get("ciemny_motyw", false);
int rekord = Preferences.Default.Get("rekord", 0);
string login = Preferences.Default.Get("ostatni_login", "");

// sprawdzenie i usuwanie
bool jest = Preferences.Default.ContainsKey("rekord");
Preferences.Default.Remove("rekord");
Preferences.Default.Clear();             // wszystko
```

- Typy: `bool`, `int`, `long`, `double`, `float`, `string`, `DateTime`.
- Na Androidzie zapisywane w **SharedPreferences**, na iOS w **NSUserDefaults**, na Windows w ustawieniach aplikacji.
- **Nie** do haseł (nie są szyfrowane) ani dużych danych.

Przykład — zapamiętanie ustawienia przełącznika:

```csharp
public MainPage()
{
    InitializeComponent();
    swPowiadomienia.IsToggled = Preferences.Default.Get("powiadomienia", true);
}

private void swPowiadomienia_Toggled(object? s, ToggledEventArgs e)
    => Preferences.Default.Set("powiadomienia", e.Value);
```

## SecureStorage

```csharp
await SecureStorage.Default.SetAsync("token", tokenZSerwera);
string? token = await SecureStorage.Default.GetAsync("token");   // null, gdy brak
SecureStorage.Default.Remove("token");                           // wylogowanie
SecureStorage.Default.RemoveAll();
```

- Tylko napisy (`string`), operacje **asynchroniczne**.
- Android: szyfrowanie kluczem z **Android Keystore**; iOS: **Keychain**; Windows: DPAPI.
- Na Androidzie przy przywracaniu kopii zapasowej dane mogą stać się nieczytelne — obsłuż wyjątek i poproś o ponowne logowanie.

## Pliki

```csharp
string katalog = FileSystem.Current.AppDataDirectory;     // prywatny katalog aplikacji
string sciezka = Path.Combine(katalog, "notatki.json");

// zapis listy obiektów jako JSON
var notatki = new List<Notatka> { new("Zakupy", "mleko, chleb") };
string json = JsonSerializer.Serialize(notatki);
await File.WriteAllTextAsync(sciezka, json);

// odczyt
List<Notatka> wczytane = new();
if (File.Exists(sciezka))
{
    string tresc = await File.ReadAllTextAsync(sciezka);
    wczytane = JsonSerializer.Deserialize<List<Notatka>>(tresc) ?? new();
}

record Notatka(string Tytul, string Tresc);
```

Pliki dołączone do aplikacji (tylko do odczytu) umieszcza się w `Resources/Raw` (akcja kompilacji **MauiAsset**) i otwiera:

```csharp
using Stream s = await FileSystem.Current.OpenAppPackageFileAsync("pytania.json");
using var reader = new StreamReader(s);
string json = await reader.ReadToEndAsync();
```

| Katalog | Właściwość | Cechy |
|---|---|---|
| dane aplikacji | `FileSystem.AppDataDirectory` | trwały, prywatny, w kopii zapasowej |
| pamięć podręczna | `FileSystem.CacheDirectory` | system może wyczyścić przy braku miejsca |
| pliki pakietu | `OpenAppPackageFileAsync` | tylko odczyt, dołączone przy kompilacji |

Zapis do wspólnej galerii lub katalogu „Pobrane” wymaga dodatkowych uprawnień i API specyficznych dla platformy.

## SQLite (w skrócie)

Lekka baza danych w jednym pliku, dostępna na wszystkich platformach. W MAUI zwykle przez pakiet **sqlite-net-pcl**:

```csharp
public class Zakup
{
    [PrimaryKey, AutoIncrement] public int Id { get; set; }
    public string Nazwa { get; set; } = "";
    public bool Kupione { get; set; }
}

var db = new SQLiteAsyncConnection(Path.Combine(FileSystem.AppDataDirectory, "zakupy.db3"));
await db.CreateTableAsync<Zakup>();
await db.InsertAsync(new Zakup { Nazwa = "Mleko" });
List<Zakup> lista = await db.Table<Zakup>().Where(z => !z.Kupione).ToListAsync();
```

(Szczegóły w temacie o aplikacji mobilnej z bazą danych.)

## Cykl życia a zapis danych

System mobilny może **zamknąć aplikację w tle** bez ostrzeżenia, by zwolnić pamięć. Dlatego:
- zapisuj dane **od razu** po zmianie albo przy przejściu w tło (`Window.Stopped` / `OnSleep`),
- nie trzymaj ważnych danych tylko w pamięci,
- odtwarzaj stan w `OnAppearing` / przy starcie.

```csharp
protected override Window CreateWindow(IActivationState? state)
{
    var okno = new Window(new AppShell());
    okno.Stopped += (s, e) => ZapiszStan();      // aplikacja schodzi do tła
    okno.Resumed += (s, e) => OdswiezDane();
    return okno;
}
```

## Prywatność i bezpieczeństwo

- dane osobowe przechowuj tylko te potrzebne (**RODO** — minimalizacja),
- sekrety wyłącznie w `SecureStorage`, nigdy w `Preferences` ani w kodzie,
- dane w `AppDataDirectory` są niedostępne dla innych aplikacji, ale na zrootowanym urządzeniu — już tak; wrażliwe dane szyfruj,
- daj użytkownikowi możliwość wyczyszczenia danych / wylogowania.

## Na egzaminie

- `Preferences.Default.Set(klucz, wartosc)` / `Get(klucz, domyslna)` — proste ustawienia.
- `SecureStorage` — tokeny i hasła (szyfrowane, asynchroniczne).
- Pliki: `FileSystem.Current.AppDataDirectory` + `File.WriteAllTextAsync`, JSON przez `JsonSerializer`.
- Wiele rekordów → SQLite.
- Zapisuj dane od razu — system może zamknąć aplikację w tle.

## Sprawdź się

1. Gdzie zapiszesz informację, czy użytkownik włączył tryb ciemny?
2. Gdzie przechowasz token sesji otrzymany z serwera i dlaczego nie w `Preferences`?
3. Co zwróci `Preferences.Default.Get("wiek", 18)`, jeśli klucza `wiek` nigdy nie zapisano?
4. Jak zapisać listę obiektów do pliku w katalogu aplikacji?
5. Dlaczego nie warto czekać z zapisem danych do momentu zamknięcia aplikacji przez użytkownika?

**Odpowiedzi:** 1. W `Preferences`. 2. W `SecureStorage` — jest szyfrowany przez system (Keystore/Keychain); `Preferences` nie są szyfrowane. 3. 18 (wartość domyślną). 4. Zserializować do JSON (`JsonSerializer.Serialize`) i zapisać `File.WriteAllTextAsync(Path.Combine(FileSystem.Current.AppDataDirectory, "plik.json"), json)`. 5. Bo system może zakończyć aplikację w tle bez żadnego ostrzeżenia — niezapisane dane przepadną.
