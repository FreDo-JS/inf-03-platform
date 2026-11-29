**W skrócie:** kolor na ekranie powstaje z mieszania trzech świateł: **R**ed, **G**reen, **B**lue (synteza addytywna). Każda składowa ma zwykle **8 bitów**, czyli wartość **0–255**, co daje 256³ ≈ **16,7 mln** kolorów (24 bity). Zapis **HEX** `#RRGGBB` to te same trzy liczby zapisane szesnastkowo — po dwie cyfry na składową. Zadanie typu „zamień `#AA41FF` na RGB” to zwykła konwersja trzech par cyfr HEX na liczby dziesiętne.

## Jak czytać zapis HEX

`#AA41FF` dzielimy na pary:

| Para | Składowa | Obliczenie | Wartość |
|---|---|---|---|
| AA | Red | 10·16 + 10 | **170** |
| 41 | Green | 4·16 + 1 | **65** |
| FF | Blue | 15·16 + 15 | **255** |

Wynik: `rgb(170, 65, 255)` — fiolet z przewagą niebieskiego.

W drugą stronę: `rgb(18, 200, 7)`:
- 18 = 1·16 + 2 → `12`
- 200 = 12·16 + 8 → `C8`
- 7 = 0·16 + 7 → `07` (zawsze **dwie** cyfry — zero wiodące!)

Wynik: `#12C807`.

## Kolory, które warto znać

| Kolor | HEX | RGB |
|---|---|---|
| czarny | `#000000` | 0, 0, 0 |
| biały | `#FFFFFF` | 255, 255, 255 |
| czerwony | `#FF0000` | 255, 0, 0 |
| zielony (lime) | `#00FF00` | 0, 255, 0 |
| niebieski | `#0000FF` | 0, 0, 255 |
| żółty | `#FFFF00` | 255, 255, 0 |
| cyjan | `#00FFFF` | 0, 255, 255 |
| magenta | `#FF00FF` | 255, 0, 255 |
| szary 50% | `#808080` | 128, 128, 128 |

Reguły do szybkiego „czytania” koloru:
- równe trzy składowe → **odcień szarości** (`#333333` ciemny, `#CCCCCC` jasny),
- dominuje jedna para → kolor wpada w tę barwę,
- czerwony + zielony = żółty, zielony + niebieski = cyjan, czerwony + niebieski = magenta (synteza addytywna, światło).

## Zapisy skrócone i rozszerzone

| Zapis | Znaczenie |
|---|---|
| `#F80` | skrót od `#FF8800` — każda cyfra podwojona |
| `#AA41FF80` | ósma i dziewiąta cyfra to **alfa** (przezroczystość): 80₁₆ = 128 ≈ 50% krycia |
| `rgba(170, 65, 255, 0.5)` | alfa jako ułamek 0–1 (CSS) |
| `#80AA41FF` | w **WPF/XAML i Androidzie** alfa jest **na początku**: `#AARRGGBB` |

Uwaga na tę różnicę: w CSS `#RRGGBBAA`, w XAML (WPF, .NET MAUI) `#AARRGGBB`.

## Modele barw

| Model | Zastosowanie | Składowe |
|---|---|---|
| **RGB** | ekrany, grafika na WWW, aplikacje | czerwony, zielony, niebieski (addytywny) |
| **CMYK** | druk | cyjan, magenta, żółty, czarny (subtraktywny) |
| **HSL / HSV** | dobór kolorów w programach graficznych | barwa (0–360°), nasycenie, jasność/wartość |

## Kolory w kodzie

```csharp
// WinForms
button1.BackColor = Color.FromArgb(170, 65, 255);
button1.BackColor = ColorTranslator.FromHtml("#AA41FF");

// rozbicie koloru HEX na składowe
string hex = "AA41FF";
int r = Convert.ToInt32(hex.Substring(0, 2), 16);  // 170
int g = Convert.ToInt32(hex.Substring(2, 2), 16);  // 65
int b = Convert.ToInt32(hex.Substring(4, 2), 16);  // 255
```

```xml
<!-- XAML (WPF / .NET MAUI): #AARRGGBB albo #RRGGBB -->
<Button Background="#AA41FF" />
<Label TextColor="#80AA41FF" />
```

```javascript
// JavaScript: z HEX na RGB
const hex = "#AA41FF";
const r = parseInt(hex.slice(1, 3), 16);
const g = parseInt(hex.slice(3, 5), 16);
const b = parseInt(hex.slice(5, 7), 16);

// z RGB na HEX — padStart pilnuje dwóch cyfr
const naHex = (n) => n.toString(16).padStart(2, "0").toUpperCase();
"#" + naHex(18) + naHex(200) + naHex(7);   // "#12C807"
```

W React (zadania z suwakami R, G, B) kolor składa się zwykle jako `` `rgb(${r}, ${g}, ${b})` `` i przypisuje do stylu bloku.

## Głębia koloru

| Bity na piksel | Liczba kolorów |
|---|---|
| 1 | 2 (czarno-biały) |
| 8 | 256 (paleta) |
| 16 (High Color) | 65 536 |
| 24 (True Color) | ok. 16,7 mln |
| 32 | 24 bity koloru + 8 bitów kanału alfa |

## Na egzaminie

- `#RRGGBB`: po **dwie** cyfry HEX na składową, każda składowa 0–255.
- `FF` = 255, `80` = 128, `00` = 0.
- Przy zamianie na HEX pamiętaj o **zerze wiodącym** (7 → `07`).
- RGB jest addytywny (światło), CMYK — subtraktywny (druk).

## Sprawdź się

1. Zamień `#1E90FF` na zapis RGB.
2. Zapisz `rgb(255, 165, 0)` w HEX.
3. Jaki kolor ma `#999999`?
4. Ile kolorów można zapisać w 24-bitowej głębi barw?
5. Czym różni się zapis `#80FF0000` w XAML od `#FF000080` w CSS?

**Odpowiedzi:** 1. rgb(30, 144, 255). 2. `#FFA500`. 3. Szary (wszystkie składowe równe, 153). 4. 2²⁴ = 16 777 216. 5. Oba oznaczają półprzezroczysty czerwony: w XAML alfa jest na początku (`#AARRGGBB`), w CSS na końcu (`#RRGGBBAA`).
