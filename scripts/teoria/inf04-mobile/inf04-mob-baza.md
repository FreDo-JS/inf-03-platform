**W skrócie:** aplikacja mobilna może korzystać z bazy danych na dwa sposoby: **lokalnie** — wbudowana baza **SQLite** w jednym pliku na urządzeniu (działa bez internetu), albo **zdalnie** — przez **API na serwerze**, który łączy się z MySQL/SQL Server/PostgreSQL. Aplikacja **nigdy nie łączy się bezpośrednio** ze zdalną bazą serwerową — dane logowania do bazy w aplikacji to luka bezpieczeństwa. W .NET MAUI lokalną bazę obsługuje się najczęściej pakietem **sqlite-net-pcl** (prosty ORM: klasa = tabela) albo **Entity Framework Core** z dostawcą SQLite.

## SQLite — cechy

| Cecha | Opis |
|---|---|
| bezserwerowa | biblioteka w aplikacji, baza to **jeden plik** (`.db3`, `.sqlite`) |
| lekka | kilkaset KB, wbudowana w Androida i iOS |
| SQL | standardowy język zapytań (`SELECT`, `INSERT`, `JOIN`…) |
| transakcje | ACID — dane spójne nawet po awarii |
| typy | dynamiczne: INTEGER, REAL, TEXT, BLOB, NULL |
| ograniczenia | jeden zapisujący naraz, brak użytkowników i uprawnień — to baza jednej aplikacji |

## Konfiguracja (sqlite-net-pcl)

1. Pakiety NuGet: **`sqlite-net-pcl`** i **`SQLitePCLRaw.bundle_green`**.
2. Model danych z atrybutami:

```csharp
using SQLite;

[Table("produkty")]
public class Produkt
{
    [PrimaryKey, AutoIncrement]
    public int Id { get; set; }

    [MaxLength(100), NotNull]
    public string Nazwa { get; set; } = "";

    public decimal Cena { get; set; }
    public int Ilosc { get; set; }

    [Indexed]
    public string Kategoria { get; set; } = "";

    public bool Kupione { get; set; }
    public DateTime Dodano { get; set; } = DateTime.Now;

    [Ignore]                                  // nie zapisywane w bazie
    public decimal Wartosc => Cena * Ilosc;
}
```

| Atrybut | Znaczenie |
|---|---|
| `[PrimaryKey]` | klucz główny |
| `[AutoIncrement]` | automatyczne numerowanie |
| `[Table("nazwa")]`, `[Column("nazwa")]` | własne nazwy tabeli i kolumny |
| `[MaxLength(n)]`, `[NotNull]`, `[Unique]` | ograniczenia |
| `[Indexed]` | indeks — szybsze wyszukiwanie |
| `[Ignore]` | właściwość pomijana |

## Warstwa dostępu do danych

```csharp
public class BazaProduktow
{
    private SQLiteAsyncConnection? db;

    private async Task Init()
    {
        if (db != null) return;                                  // inicjalizacja tylko raz
        string sciezka = Path.Combine(FileSystem.AppDataDirectory, "sklep.db3");
        db = new SQLiteAsyncConnection(sciezka,
            SQLiteOpenFlags.ReadWrite | SQLiteOpenFlags.Create | SQLiteOpenFlags.SharedCache);
        await db.CreateTableAsync<Produkt>();                    // tworzy tabelę, jeśli jej nie ma
    }

    public async Task<List<Produkt>> WszystkieAsync()
    {
        await Init();
        return await db!.Table<Produkt>().OrderBy(p => p.Nazwa).ToListAsync();
    }

    public async Task<List<Produkt>> DoKupieniaAsync()
    {
        await Init();
        return await db!.Table<Produkt>().Where(p => !p.Kupione).ToListAsync();
    }

    public async Task<Produkt?> PobierzAsync(int id)
    {
        await Init();
        return await db!.Table<Produkt>().FirstOrDefaultAsync(p => p.Id == id);
    }

    public async Task<int> ZapiszAsync(Produkt p)
    {
        await Init();
        return p.Id != 0 ? await db!.UpdateAsync(p)              // istniejący — UPDATE
                         : await db!.InsertAsync(p);             // nowy — INSERT (Id uzupełni się)
    }

    public async Task<int> UsunAsync(Produkt p)
    {
        await Init();
        return await db!.DeleteAsync(p);
    }

    // surowy SQL z parametrami (nigdy nie sklejaj zapytań z danymi użytkownika!)
    public async Task<List<Produkt>> SzukajAsync(string fraza)
    {
        await Init();
        return await db!.QueryAsync<Produkt>(
            "SELECT * FROM produkty WHERE Nazwa LIKE ? ORDER BY Cena", $"%{fraza}%");
    }
}
```

Rejestracja w `MauiProgram.cs` (wstrzykiwanie zależności):

```csharp
builder.Services.AddSingleton<BazaProduktow>();
builder.Services.AddTransient<MainPage>();
```

```csharp
public partial class MainPage : ContentPage
{
    private readonly BazaProduktow baza;
    public MainPage(BazaProduktow baza)          // MAUI przekaże obiekt automatycznie
    {
        InitializeComponent();
        this.baza = baza;
    }

    protected override async void OnAppearing()
    {
        base.OnAppearing();
        lista.ItemsSource = await baza.WszystkieAsync();
    }

    private async void OnDodaj(object? s, EventArgs e)
    {
        if (string.IsNullOrWhiteSpace(entNazwa.Text)) return;
        await baza.ZapiszAsync(new Produkt { Nazwa = entNazwa.Text.Trim(), Ilosc = 1 });
        entNazwa.Text = "";
        lista.ItemsSource = await baza.WszystkieAsync();
    }
}
```

## CRUD a SQL

| Operacja | sqlite-net | SQL |
|---|---|---|
| **C**reate | `InsertAsync(obiekt)` | `INSERT INTO produkty (Nazwa, Cena) VALUES (?, ?)` |
| **R**ead | `Table<T>().Where(...).ToListAsync()` | `SELECT * FROM produkty WHERE ...` |
| **U**pdate | `UpdateAsync(obiekt)` | `UPDATE produkty SET Cena = ? WHERE Id = ?` |
| **D**elete | `DeleteAsync(obiekt)` | `DELETE FROM produkty WHERE Id = ?` |

## Relacje

sqlite-net nie ma automatycznych relacji — klucz obcy zapisuje się jako zwykłą kolumnę i łączy zapytaniem:

```csharp
public class Kategoria { [PrimaryKey, AutoIncrement] public int Id { get; set; } public string Nazwa { get; set; } = ""; }
public class Produkt { /* ... */ [Indexed] public int KategoriaId { get; set; } }

var wynik = await db.QueryAsync<ProduktZKategoria>(
    @"SELECT p.Nazwa, k.Nazwa AS Kategoria
      FROM Produkt p JOIN Kategoria k ON p.KategoriaId = k.Id");
```

Przy bardziej złożonym modelu wygodniejszy jest **Entity Framework Core** (`Microsoft.EntityFrameworkCore.Sqlite`) z nawigacją między encjami i migracjami.

## Zmiana struktury bazy (migracje)

Po aktualizacji aplikacji użytkownik ma **starą** bazę na telefonie. `CreateTableAsync` dodaje brakujące kolumny, ale nie usuwa i nie zmienia istniejących. Większe zmiany wymagają numeru wersji schematu (np. w `Preferences`) i skryptów migracji przy starcie aplikacji.

## Baza zdalna — przez API

```text
[Aplikacja MAUI] --HTTPS + JSON--> [API: ASP.NET Core / PHP / Node] --SQL--> [MySQL / SQL Server]
```

Dlaczego nie bezpośrednio:
- dane logowania do bazy w aplikacji można wydobyć (dekompilacja APK),
- każdy użytkownik miałby pełny dostęp do bazy — brak kontroli uprawnień,
- serwer bazy musiałby być wystawiony do internetu,
- zmiana schematu wymagałaby aktualizacji wszystkich aplikacji.

API sprawdza tożsamość (token), uprawnienia i poprawność danych, a dopiero potem wykonuje zapytanie.

### Synchronizacja offline–online

Częsty wzorzec: dane w lokalnym SQLite (szybko, offline), zmiany oznaczane flagą „do wysłania”, a po odzyskaniu sieci wysyłane do API. Konflikty (ta sama pozycja zmieniona na dwóch urządzeniach) rozstrzyga reguła, np. „wygrywa nowsza zmiana”.

## Podgląd bazy podczas testów

- plik bazy na emulatorze Androida: **Device File Explorer** (Android Studio) lub `adb`,
- otwarcie pliku `.db3` w **DB Browser for SQLite**,
- ścieżkę wypisz w kodzie: `Debug.WriteLine(FileSystem.AppDataDirectory);`.

## Na egzaminie

- Lokalnie: **SQLite** (plik w `FileSystem.AppDataDirectory`), pakiet **sqlite-net-pcl**.
- `[PrimaryKey, AutoIncrement]`, `CreateTableAsync<T>()`, `InsertAsync`, `UpdateAsync`, `DeleteAsync`, `Table<T>().ToListAsync()`.
- Zapytania z parametrami `?` — nigdy sklejanie tekstu.
- Zdalna baza tylko **przez API**, nie bezpośrednio z aplikacji.
- Operacje asynchroniczne (`await`), żeby nie blokować interfejsu.

## Sprawdź się

1. Gdzie na urządzeniu powinien znajdować się plik bazy SQLite aplikacji?
2. Jakie atrybuty nadasz właściwości `Id`, by była automatycznie numerowanym kluczem głównym?
3. Dlaczego aplikacja mobilna nie powinna łączyć się bezpośrednio z serwerową bazą MySQL?
4. Jak pobrać z bazy wszystkie produkty z kategorii podanej przez użytkownika, bezpiecznie?
5. Którą metodą zapiszesz obiekt, który już istnieje w bazie, po zmianie jego ceny?

**Odpowiedzi:** 1. W prywatnym katalogu aplikacji — `FileSystem.AppDataDirectory`. 2. `[PrimaryKey, AutoIncrement]`. 3. Dane logowania do bazy można wydobyć z aplikacji, nie ma kontroli uprawnień, a serwer bazy musiałby być dostępny z internetu — komunikacja powinna iść przez API. 4. `db.Table<Produkt>().Where(p => p.Kategoria == kategoria).ToListAsync()` albo `QueryAsync<Produkt>("SELECT * FROM produkty WHERE Kategoria = ?", kategoria)`. 5. `UpdateAsync(obiekt)`.
