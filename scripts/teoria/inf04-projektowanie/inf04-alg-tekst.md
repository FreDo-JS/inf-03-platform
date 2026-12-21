**W skrócie:** algorytmy tekstowe przetwarzają napisy znak po znaku: odwracają je, sprawdzają **palindromy** i **anagramy**, zliczają znaki, wyszukują **wzorzec** w tekście. Najprostsze **szyfry** też są algorytmami tekstowymi: **szyfr Cezara** przesuwa każdą literę o stałą liczbę pozycji w alfabecie (szyfr podstawieniowy), a **szyfry przestawieniowe** nie zmieniają liter, tylko ich **kolejność**. To częsty temat zadania konsolowego na egzaminie praktycznym.

## Podstawowe operacje na napisach (C#)

| Operacja | Kod |
|---|---|
| długość | `s.Length` |
| znak o indeksie | `s[i]` (od 0) |
| fragment | `s.Substring(start, dlugosc)` |
| wielkie / małe litery | `s.ToUpper()`, `s.ToLower()` |
| czy litera / cyfra | `char.IsLetter(c)`, `char.IsDigit(c)` |
| usunięcie spacji z końców | `s.Trim()` |
| podział na słowa | `s.Split(' ', StringSplitOptions.RemoveEmptyEntries)` |
| zamiana | `s.Replace("a", "b")` |
| wyszukanie | `s.IndexOf("kot")`, `s.Contains("kot")` |
| odwrócenie | `new string(s.Reverse().ToArray())` |
| kod znaku | `(int)c`, znak z kodu `(char)65` |

Napisy w C# są **niezmienne** — przy budowaniu wyniku w pętli używaj `StringBuilder`.

## Klasyczne algorytmy

### Odwracanie napisu

```csharp
static string Odwroc(string s)
{
    char[] t = s.ToCharArray();
    for (int i = 0, j = t.Length - 1; i < j; i++, j--)
        (t[i], t[j]) = (t[j], t[i]);
    return new string(t);
}
```

### Palindrom

Słowo czytane tak samo od przodu i od tyłu (kajak, „Kobyła ma mały bok” po usunięciu spacji i wielkości liter).

```csharp
static bool Palindrom(string s)
{
    string t = new string(s.Where(char.IsLetterOrDigit).ToArray()).ToLower();
    for (int i = 0; i < t.Length / 2; i++)
        if (t[i] != t[t.Length - 1 - i]) return false;
    return true;
}
```

### Anagram

Dwa słowa składają się z tych samych liter w innej kolejności (*kot* — *tok*). Sposoby: posortować litery obu słów i porównać, albo policzyć wystąpienia liter.

```csharp
static bool Anagram(string a, string b)
{
    if (a.Length != b.Length) return false;
    var licz = new int[char.MaxValue + 1];
    foreach (char c in a.ToLower()) licz[c]++;
    foreach (char c in b.ToLower()) if (--licz[c] < 0) return false;
    return true;
}
```

### Zliczanie samogłosek, słów, częstość znaków

```csharp
int samogloski = s.ToLower().Count(c => "aąeęioóuy".Contains(c));
int slowa = s.Split(' ', StringSplitOptions.RemoveEmptyEntries).Length;

var czestosc = new Dictionary<char, int>();
foreach (char c in s) czestosc[c] = czestosc.GetValueOrDefault(c) + 1;
```

### Wyszukiwanie wzorca (naiwne)

Sprawdzamy każdą pozycję startową tekstu: czy kolejne znaki zgadzają się ze wzorcem. Złożoność O(n·m). Szybsze algorytmy: **KMP** (Knuth–Morris–Pratt) i **Boyer–Moore** — nie cofają się niepotrzebnie w tekście.

```csharp
static List<int> ZnajdzWszystkie(string tekst, string wzorzec)
{
    var wyniki = new List<int>();
    for (int i = 0; i <= tekst.Length - wzorzec.Length; i++)
    {
        int j = 0;
        while (j < wzorzec.Length && tekst[i + j] == wzorzec[j]) j++;
        if (j == wzorzec.Length) wyniki.Add(i);
    }
    return wyniki;
}
```

## Szyfr Cezara

Każdą literę zastępujemy literą przesuniętą o **k** pozycji w alfabecie (Juliusz Cezar używał k = 3). Po `Z` wracamy do `A` — stąd **modulo 26**.

| Jawny | A | B | C | X | Y | Z |
|---|---|---|---|---|---|---|
| Szyfr (k=3) | D | E | F | A | B | C |

Wzory (litery numerowane od 0): szyfrowanie `(x + k) mod 26`, deszyfrowanie `(x − k + 26) mod 26`.

```csharp
static string Cezar(string tekst, int k)
{
    k = ((k % 26) + 26) % 26;                 // obsługa ujemnego i dużego klucza
    var sb = new System.Text.StringBuilder();
    foreach (char c in tekst)
    {
        if (c >= 'A' && c <= 'Z') sb.Append((char)('A' + (c - 'A' + k) % 26));
        else if (c >= 'a' && c <= 'z') sb.Append((char)('a' + (c - 'a' + k) % 26));
        else sb.Append(c);                    // spacje, cyfry, polskie znaki bez zmian
    }
    return sb.ToString();
}
// Cezar("Ala ma kota", 3)  → "Dod pd nrwd"
// deszyfrowanie: Cezar(szyfrogram, -3)
```

**ROT13** to szyfr Cezara z k = 13 — zaszyfrowanie dwa razy przywraca tekst.

Słabość: tylko **25 kluczy** — łamie się go **atakiem brute force** (sprawdzenie wszystkich przesunięć) albo **analizą częstości** liter (najczęstsza litera szyfrogramu odpowiada najczęstszej literze języka).

![Animacja: dwa koła z alfabetem przesuniętym o klucz k pokazują, jak każda litera zamienia się na inną](#wizualizacja-szyfr-cezara)

## Szyfry przestawieniowe (transpozycyjne)

Litery zostają te same, zmienia się ich **kolejność**.

### Przestawienie par / odwrócenie

Najprostsze: zamiana sąsiednich znaków parami (`INFORMATYKA` → `NIOFMRTAKYA`) albo odwrócenie tekstu.

### Szyfr płotkowy (rail fence)

Tekst zapisujemy zygzakiem w *n* wierszach, a odczytujemy wierszami. Dla `PROGRAMISTA` i 2 wierszy:

```text
P . O . R . M . S . A
. R . G . A . I . T .
```

Szyfrogram: `PORMSA` + `RGAIT` = `PORMSARGAIT`.

### Szyfr kolumnowy

Tekst wpisujemy wierszami do tabeli o *k* kolumnach i odczytujemy **kolumnami** (często w kolejności wyznaczonej przez słowo-klucz).

```csharp
static string Kolumnowy(string tekst, int kolumny)
{
    var sb = new System.Text.StringBuilder();
    for (int k = 0; k < kolumny; k++)
        for (int i = k; i < tekst.Length; i += kolumny)
            sb.Append(tekst[i]);
    return sb.ToString();
}
// Kolumnowy("PROGRAMISTA", 3) → "PGMTRRIAOAS"
```

## Podstawienie a przestawienie

| | Podstawieniowy (Cezar, Vigenère) | Przestawieniowy (płotkowy, kolumnowy) |
|---|---|---|
| Co się zmienia | **litery** | **kolejność** liter |
| Częstość liter w szyfrogramie | inna niż w języku | taka sama jak w języku |
| Przykład | `KOT` → `NRW` | `KOT` → `TOK` |

**Szyfr Vigenère'a** — wieloalfabetowy: przesunięcie zmienia się według kolejnych liter słowa-klucza, co utrudnia analizę częstości.

Współczesne szyfrowanie (AES, RSA) ma zupełnie inną budowę; szyfry klasyczne służą dziś tylko do nauki. **Hasła** nie szyfruje się, lecz **haszuje** (bcrypt, Argon2) — funkcja skrótu jest jednokierunkowa.

## Na egzaminie

- Cezar: `(x + k) mod 26`, odszyfrowanie przesunięciem `−k`; poza literami znaki bez zmian.
- Przestawieniowy zmienia **kolejność**, nie litery.
- Palindrom: porównanie znaku `i` ze znakiem `n − 1 − i`.
- Wielkość liter i spacje — zawsze sprawdź w treści zadania, jak je traktować.

## Sprawdź się

1. Zaszyfruj słowo `ZEBRA` szyfrem Cezara z kluczem 2.
2. Dlaczego w szyfrze Cezara stosuje się operację modulo 26?
3. Ile jest sensownych kluczy szyfru Cezara dla alfabetu łacińskiego i jak to wykorzystać do złamania szyfru?
4. Czym różni się szyfr przestawieniowy od podstawieniowego?
5. Napisz warunek pętli sprawdzającej palindrom — do którego indeksu wystarczy porównywać?

**Odpowiedzi:** 1. `BGDTC`. 2. Żeby po literze Z wrócić na początek alfabetu (zawinięcie). 3. 25 (przesunięcia 1–25); wystarczy sprawdzić wszystkie i wybrać sensowny tekst (brute force). 4. Przestawieniowy zmienia kolejność liter, podstawieniowy zastępuje litery innymi. 5. Do połowy długości: `i < t.Length / 2`.
