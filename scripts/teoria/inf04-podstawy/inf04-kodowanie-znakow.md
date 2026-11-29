**W skrócie:** komputer przechowuje tylko liczby, więc każdy znak tekstu ma przypisany **kod**. **ASCII** to 7-bitowa tabela 128 znaków (litery łacińskie, cyfry, znaki sterujące) — bez polskich liter. **Unicode** to jedna wspólna lista wszystkich znaków świata (ponad 150 tys.), a **UTF-8** to najpopularniejszy sposób zapisania kodów Unicode w bajtach: znaki ASCII zajmują **1 bajt**, polskie litery **2 bajty**, emoji **4 bajty**. Błędne kodowanie daje „krzaczki” typu `Ä…` zamiast `ą`.

## ASCII

| Zakres kodów | Zawartość |
|---|---|
| 0–31, 127 | znaki sterujące: 9 = tabulator (`\t`), 10 = nowa linia LF (`\n`), 13 = powrót karetki CR (`\r`) |
| 32 | spacja |
| 48–57 | cyfry `0`–`9` |
| 65–90 | wielkie litery `A`–`Z` |
| 97–122 | małe litery `a`–`z` |

Zależności, które często wykorzystuje się w zadaniach:
- `'a'` − `'A'` = **32** — zmiana wielkości litery to dodanie lub odjęcie 32 (w binarnym: zmiana jednego bitu),
- cyfra znakowa na liczbę: `'7'` − `'0'` = 7,
- kolejne litery mają kolejne kody — na tym opiera się **szyfr Cezara**.

```csharp
char c = 'A';
int kod = (int)c;          // 65
char nast = (char)(c + 1); // 'B'
char mala = (char)(c + 32);// 'a'
int cyfra = '7' - '0';     // 7
```

**Rozszerzone ASCII** (kody 128–255) nie jest jednym standardem — różne strony kodowe przypisywały tam różne znaki: **ISO-8859-2** (Latin-2, polskie znaki na Linuksie i WWW), **Windows-1250** (Windows), **CP852** (konsola DOS). Ten sam bajt mógł znaczyć `ą` w jednym kodowaniu i coś zupełnie innego w drugim — stąd dawne „krzaczki”.

## Unicode i UTF-8

**Unicode** przypisuje każdemu znakowi **punkt kodowy** zapisywany jako `U+` i liczba HEX: `A` = U+0041, `ą` = U+0105, `€` = U+20AC, 😀 = U+1F600.

**UTF-8** zapisuje te punkty kodowe zmienną liczbą bajtów:

| Zakres punktów kodowych | Bajty | Przykład |
|---|---|---|
| U+0000 – U+007F | 1 | `A` → `41` (zgodne z ASCII) |
| U+0080 – U+07FF | 2 | `ą` → `C4 85` |
| U+0800 – U+FFFF | 3 | `€` → `E2 82 AC` |
| U+10000 – U+10FFFF | 4 | 😀 → `F0 9F 98 80` |

Zalety UTF-8: **pełna zgodność z ASCII**, brak problemów z kolejnością bajtów, oszczędność miejsca dla tekstów łacińskich. To domyślne kodowanie WWW, JSON-a, plików źródłowych, Gita.

Inne kodowania Unicode:
- **UTF-16** — 2 lub 4 bajty na znak; używa go wewnętrznie **C#/.NET, Java i JavaScript** (typ `char` to 16 bitów).
- **UTF-32** — zawsze 4 bajty; proste, ale marnuje miejsce.

**BOM** (Byte Order Mark, U+FEFF) — opcjonalny znacznik na początku pliku. W UTF-8 bywa przyczyną „dziwnych znaków” na początku strony lub błędów parsowania — lepiej zapisywać pliki jako UTF-8 bez BOM.

## Długość tekstu a liczba bajtów

```csharp
string s = "żółw";
s.Length;                                  // 4 znaki
System.Text.Encoding.UTF8.GetBytes(s).Length; // 7 bajtów (ż, ó, ł po 2 + w)
```

```javascript
"żółw".length;                         // 4
new TextEncoder().encode("żółw").length; // 7
"😀".length;                           // 2 — emoji to w UTF-16 para zastępcza!
```

## Skąd się biorą „krzaczki” (mojibake)

Tekst zapisany w jednym kodowaniu odczytano w innym. Najczęściej plik jest w UTF-8, a program czyta go jako Windows-1250 lub ISO-8859-2: `ą` (bajty `C4 85`) wyświetla się jako dwa znaki `Ä…`.

Rozwiązanie — wszędzie to samo kodowanie:
- pliki źródłowe zapisane jako UTF-8,
- w HTML: `<meta charset="utf-8">` (w kodzie), w nagłówku HTTP: `Content-Type: text/html; charset=utf-8`,
- baza danych: `utf8mb4` w MySQL (zwykłe `utf8` w MySQL obsługuje tylko 3 bajty, więc nie zapisze emoji),
- konsola C#: `Console.OutputEncoding = System.Text.Encoding.UTF8;` gdy polskie znaki wyświetlają się źle.

## Inne reprezentacje danych (dla pełnego obrazu)

| Dane | Reprezentacja |
|---|---|
| liczby całkowite | binarnie, ujemne w kodzie U2 |
| liczby rzeczywiste | zmiennoprzecinkowo (IEEE 754): znak, wykładnik, mantysa — stąd `0.1 + 0.2 != 0.3` |
| wartości logiczne | 0 / 1 (zwykle cały bajt) |
| obraz | piksele, każdy jako składowe RGB |
| dźwięk | próbki amplitudy (np. 44 100 próbek na sekundę) |

## Na egzaminie

- ASCII: 7 bitów, 128 znaków; `A` = 65, `a` = 97, `0` = 48.
- UTF-8: 1–4 bajty na znak, zgodny z ASCII; polskie litery — 2 bajty.
- C#, Java i JavaScript trzymają tekst w UTF-16.
- „Krzaczki” = niezgodność kodowania zapisu i odczytu.

## Sprawdź się

1. Jaki kod ASCII ma litera `C`, a jaki `c`?
2. Ile bajtów zajmuje w UTF-8 słowo „kot”, a ile „koń”?
3. Dlaczego UTF-8 jest zgodny z ASCII?
4. Na stronie zamiast „ł” widać „Ĺ‚”. Co jest najbardziej prawdopodobną przyczyną?
5. Jak w C# zamienić znak `'5'` na liczbę 5 bez metod konwersji?

**Odpowiedzi:** 1. `C` = 67, `c` = 99. 2. „kot” — 3 bajty, „koń” — 4 bajty (ń zajmuje 2). 3. Znaki o kodach 0–127 zapisuje jednym bajtem o tej samej wartości co w ASCII. 4. Tekst zapisany w UTF-8 jest odczytywany jako Windows-1250/ISO-8859-2 (np. brak `charset=utf-8`). 5. `'5' - '0'`.
