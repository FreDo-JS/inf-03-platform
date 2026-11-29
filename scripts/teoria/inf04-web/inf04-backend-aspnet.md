**W skrócie:** **ASP.NET Core Web API** to framework .NET do budowy **backendu** — serwera, który udostępnia dane i logikę przez **REST API** (HTTP + JSON). Frontend (React, Angular, aplikacja mobilna) wysyła żądania, a API je obsługuje w **kontrolerach** (klasy z akcjami oznaczonymi `[HttpGet]`, `[HttpPost]`…) albo w lżejszym stylu **Minimal API** (`app.MapGet(...)`). Dane w bazie obsługuje zwykle **Entity Framework Core** (ORM). Żeby frontend z innego adresu (np. `localhost:3000`) mógł czytać odpowiedzi, API musi mieć skonfigurowany **CORS**.

## Tworzenie projektu

```bash
dotnet new webapi -n SklepApi            # szablon Web API
cd SklepApi
dotnet run                               # serwer Kestrel, np. http://localhost:5xxx
dotnet watch                             # z automatycznym przeładowaniem po zmianach
```

Visual Studio: **ASP.NET Core Web API** → zaznaczone „Użyj kontrolerów” (lub Minimal API) → OpenAPI/Swagger. Po uruchomieniu w przeglądarce otwiera się interfejs **Swagger/Scalar** do testowania punktów końcowych. Port zapisany jest w `Properties/launchSettings.json`.

## Minimal API

```csharp
// Program.cs
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddCors(o => o.AddPolicy("front", p =>
    p.WithOrigins("http://localhost:3000", "http://localhost:5173")
     .AllowAnyHeader().AllowAnyMethod()));
var app = builder.Build();
app.UseCors("front");

var produkty = new List<Produkt>
{
    new(1, "Mysz", 49.99m),
    new(2, "Klawiatura", 129m)
};

app.MapGet("/api/produkty", () => produkty);

app.MapGet("/api/produkty/{id:int}", (int id) =>
    produkty.FirstOrDefault(p => p.Id == id) is { } p ? Results.Ok(p) : Results.NotFound());

app.MapPost("/api/produkty", (Produkt nowy) =>
{
    if (string.IsNullOrWhiteSpace(nowy.Nazwa) || nowy.Cena < 0)
        return Results.BadRequest("Niepoprawne dane");
    var p = nowy with { Id = produkty.Max(x => x.Id) + 1 };
    produkty.Add(p);
    return Results.Created($"/api/produkty/{p.Id}", p);
});

app.MapDelete("/api/produkty/{id:int}", (int id) =>
    produkty.RemoveAll(p => p.Id == id) > 0 ? Results.NoContent() : Results.NotFound());

app.Run();

record Produkt(int Id, string Nazwa, decimal Cena);
```

Obiekty zwracane z punktów końcowych są **automatycznie serializowane do JSON**, a dane z treści żądania — deserializowane (nazwy właściwości w JSON domyślnie w **camelCase**: `nazwa`, `cena`).

## Kontrolery

```csharp
[ApiController]
[Route("api/[controller]")]                    // → /api/produkty
public class ProduktyController : ControllerBase
{
    private readonly SklepContext db;
    public ProduktyController(SklepContext db) => this.db = db;   // wstrzykiwanie zależności

    [HttpGet]                                   // GET /api/produkty?kategoria=3
    public async Task<ActionResult<List<Produkt>>> Lista([FromQuery] int? kategoria)
    {
        var q = db.Produkty.AsQueryable();
        if (kategoria != null) q = q.Where(p => p.KategoriaId == kategoria);
        return await q.OrderBy(p => p.Nazwa).ToListAsync();
    }

    [HttpGet("{id:int}")]                       // GET /api/produkty/5
    public async Task<ActionResult<Produkt>> Jeden(int id)
    {
        var p = await db.Produkty.FindAsync(id);
        return p is null ? NotFound() : Ok(p);
    }

    [HttpPost]                                  // POST /api/produkty
    public async Task<ActionResult<Produkt>> Dodaj(ProduktDto dto)
    {
        var p = new Produkt { Nazwa = dto.Nazwa, Cena = dto.Cena };
        db.Produkty.Add(p);
        await db.SaveChangesAsync();
        return CreatedAtAction(nameof(Jeden), new { id = p.Id }, p);   // 201 + nagłówek Location
    }

    [HttpPut("{id:int}")]
    public async Task<IActionResult> Zmien(int id, ProduktDto dto)
    {
        var p = await db.Produkty.FindAsync(id);
        if (p is null) return NotFound();
        p.Nazwa = dto.Nazwa;
        p.Cena = dto.Cena;
        await db.SaveChangesAsync();
        return NoContent();                     // 204
    }

    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Usun(int id)
    {
        var p = await db.Produkty.FindAsync(id);
        if (p is null) return NotFound();
        db.Produkty.Remove(p);
        await db.SaveChangesAsync();
        return NoContent();
    }
}
```

| Atrybut / metoda | Znaczenie |
|---|---|
| `[ApiController]` | automatyczna walidacja modelu (400 przy błędach), wiązanie parametrów |
| `[Route("api/[controller]")]` | adres bazowy z nazwy klasy (bez „Controller”) |
| `[HttpGet]`, `[HttpPost]`, `[HttpPut]`, `[HttpDelete]` | metoda HTTP akcji |
| `[FromQuery]`, `[FromRoute]`, `[FromBody]`, `[FromHeader]` | skąd pochodzi parametr |
| `Ok()`, `Created…()`, `NoContent()`, `BadRequest()`, `NotFound()`, `Unauthorized()`, `Forbid()` | odpowiedzi z kodami 200, 201, 204, 400, 404, 401, 403 |

## Walidacja danych wejściowych

```csharp
public class ProduktDto
{
    [Required(ErrorMessage = "Nazwa jest wymagana")]
    [StringLength(100, MinimumLength = 2)]
    public string Nazwa { get; set; } = "";

    [Range(0, 100000)]
    public decimal Cena { get; set; }

    [EmailAddress] public string? EmailKontaktowy { get; set; }
}
```

Z `[ApiController]` niepoprawne dane zwracają automatycznie **400** ze szczegółami błędów. **DTO** (obiekt transferu danych) oddziela to, co przychodzi z zewnątrz, od encji w bazie — klient nie ustawi np. pola `Id` czy `CzyAdmin`.

## Entity Framework Core — baza danych

```csharp
public class Produkt
{
    public int Id { get; set; }                       // klucz główny z konwencji
    public string Nazwa { get; set; } = "";
    public decimal Cena { get; set; }
    public int KategoriaId { get; set; }              // klucz obcy
    public Kategoria? Kategoria { get; set; }         // właściwość nawigacyjna
}

public class SklepContext : DbContext
{
    public SklepContext(DbContextOptions<SklepContext> o) : base(o) { }
    public DbSet<Produkt> Produkty => Set<Produkt>();
    public DbSet<Kategoria> Kategorie => Set<Kategoria>();
}

// Program.cs
builder.Services.AddDbContext<SklepContext>(o =>
    o.UseSqlServer(builder.Configuration.GetConnectionString("Sklep")));
    // MySQL: UseMySql(..., ServerVersion.AutoDetect(...)) (pakiet Pomelo), SQLite: UseSqlite(...)
```

Łańcuch połączenia w `appsettings.json` (sekrety produkcyjne — w zmiennych środowiskowych lub menedżerze sekretów, nie w repozytorium):

```json
{ "ConnectionStrings": { "Sklep": "Server=localhost;Database=sklep;Trusted_Connection=True;TrustServerCertificate=True" } }
```

Migracje (tworzenie tabel z klas):

```bash
dotnet tool install --global dotnet-ef
dotnet ef migrations add Poczatek
dotnet ef database update
```

EF Core tłumaczy LINQ na SQL i używa **parametrów** — chroni przed SQL injection.

## Potok żądań (middleware) i Program.cs

```csharp
var app = builder.Build();
if (app.Environment.IsDevelopment()) app.MapOpenApi();   // dokumentacja API tylko w dev
app.UseHttpsRedirection();
app.UseCors("front");
app.UseAuthentication();     // kim jest użytkownik (np. token JWT)
app.UseAuthorization();      // co mu wolno — [Authorize] na kontrolerach
app.MapControllers();
app.Run();
```

Kolejność middleware ma znaczenie: każde żądanie przechodzi przez nie po kolei.

## Komunikacja z frontendem

```javascript
// React
const odp = await fetch("http://localhost:5080/api/produkty", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ nazwa: "Mysz", cena: 49.99 }),
});
if (odp.status === 400) {
  const bledy = await odp.json();          // szczegóły walidacji
}
```

**CORS** (Cross-Origin Resource Sharing): przeglądarka blokuje odczyt odpowiedzi z innego **pochodzenia** (schemat + domena + **port**). `localhost:3000` i `localhost:5080` to różne pochodzenia, więc API musi zwrócić nagłówek `Access-Control-Allow-Origin`. Alternatywa w trakcie developmentu: **proxy** serwera deweloperskiego (`"proxy"` w `package.json` CRA, `server.proxy` w Vite).

## Zabezpieczenie API

```csharp
[Authorize]                                 // tylko zalogowani
[Authorize(Roles = "Admin")]                // tylko rola Admin
[AllowAnonymous]                            // wyjątek — publiczna akcja
```

Uwierzytelnianie zwykle tokenem **JWT** w nagłówku `Authorization: Bearer …` albo ciasteczkiem sesyjnym (ASP.NET Core Identity).

## Na egzaminie

- Szablon **ASP.NET Core Web API**; `dotnet run`, testowanie w Swaggerze lub Postmanie.
- Kontroler: `[ApiController]`, `[Route("api/[controller]")]`, akcje `[HttpGet]`, `[HttpPost("{id}")]`…
- Zwracane kody: `Ok` 200, `Created` 201, `NoContent` 204, `BadRequest` 400, `NotFound` 404.
- Dane w JSON; walidacja atrybutami (`[Required]`, `[Range]`) — 400 automatycznie.
- Frontend na innym porcie → **CORS** w API.

## Sprawdź się

1. Jak zapisać akcję kontrolera obsługującą `DELETE /api/uczniowie/7`?
2. Jaki kod odpowiedzi zwrócisz po utworzeniu nowego zasobu i jaką metodą w kontrolerze?
3. Aplikacja React na porcie 3000 dostaje błąd CORS przy wywołaniu API na porcie 5080. Co trzeba skonfigurować?
4. Po co stosuje się DTO zamiast przyjmować w akcji bezpośrednio encję z bazy?
5. Jak EF Core chroni przed SQL injection?

**Odpowiedzi:** 1. W `UczniowieController` z `[Route("api/[controller]")]`: `[HttpDelete("{id:int}")] public async Task<IActionResult> Usun(int id) { ... }`. 2. 201 Created — `CreatedAtAction(...)` (lub `Created(...)`). 3. Politykę CORS w API: `AddCors` z `WithOrigins("http://localhost:3000")` i `app.UseCors(...)`. 4. Żeby klient nie mógł ustawić pól, których nie powinien (Id, uprawnienia), oddzielić kontrakt API od struktury bazy i walidować tylko dane wejściowe. 5. Tłumaczy zapytania LINQ na SQL z parametrami, więc dane użytkownika nie są doklejane do treści zapytania.
